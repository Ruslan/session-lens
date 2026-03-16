# frozen_string_literal: true

# --- Provider for OpenCode Format ---

class OpenCodeProvider
  def self.detect(json)
    json.is_a?(Hash) && json.key?('info') && json.key?('messages')
  end

  def self.parse(json)
    info = json['info'] || {}
    messages = []
    cum_dur = 0.0

    (json['messages'] || []).each do |m|
      m_info = m['info'] || {}

      # 1. Build ToolCall objects first
      tcs = (m['parts'] || []).select { |p| p['type'] == 'tool' }.map do |p|
        time = p['time']
        duration = time && time['end'] && time['start'] ? (time['end'] - time['start']) / 1000.0 : 0.0

        ToolCall.new(
          function_name: p['tool'],
          is_success: p.dig('state', 'status') == 'completed',
          arguments: p.dig('state', 'input'),
          output: p.dig('state', 'output'),
          call_id: p['callID'],
          duration: duration
        )
      end

      # 2. Main message (User or Assistant Call)
      msg = Message.new(
        role: m_info['role'],
        created_at: Time.at((m_info.dig('time', 'created') || 0) / 1000.0),
        content: (m['parts'] || []).select { |p| p['type'] == 'text' }.map { |p| p['text'] }.join("\n"),
        reasoning: (m['parts'] || []).select { |p| p['type'] == 'reasoning' }.map { |p| p['text'] }.join("\n"),
        cost: m_info['cost'].to_f,
        tool_calls: tcs,
        raw_info: m_info,
        finish_reason: m_info['finish']
      )

      # Metrics for assistant
      if msg.role == 'assistant'
        tokens = m_info['tokens'] || {}
        msg.tokens_input = tokens['input'].to_i
        msg.tokens_output = tokens['output'].to_i
        msg.tokens_cached = tokens.dig('cache', 'read').to_i

        if m_info.dig('time', 'completed') && m_info.dig('time', 'created')
          msg.duration_generation = (m_info['time']['completed'] - m_info['time']['created']) / 1000.0
        end
        msg.tps = tokens['output'].to_f / msg.duration_generation if msg.duration_generation.positive?

        (m['parts'] || []).each do |p|
          if p['type'] == 'reasoning' && p.dig('time', 'end') && p.dig('time', 'start')
            msg.duration_thinking += (p['time']['end'] - p['time']['start']) / 1000.0
          end
        end
      end

      msg.cumulative_duration = cum_dur + msg.duration_generation
      cum_dur = msg.cumulative_duration
      messages << msg

      # 3. Virtual "Tool" result messages (one for each tool call)
      tcs.each do |tc|
        tool_msg = Message.new(
          role: 'tool',
          created_at: msg.created_at + tc.duration,
          content: tc.output,
          tool_calls: [tc], # Keep TC for metrics/status in footer
          raw_info: {}
        )
        messages << tool_msg
      end
    end

    time_info = info['time'] || {}
    dur_total = time_info['updated'] && time_info['created'] ? (time_info['updated'] - time_info['created']) / 1000.0 : 0.0

    l = Loop.new(messages: messages, duration_total: dur_total)

    # Model info
    agent_model = nil
    first_ast = (json['messages'] || []).find { |m| m.dig('info', 'role') == 'assistant' }
    if first_ast
      model_name = first_ast.dig('info', 'modelID') || first_ast.dig('info', 'model', 'modelID')
      agent_model = Struct.new(:name).new(model_name)
    end

    Execution.new(id: info['id'], title: info['title'], loop: l, agent_model: agent_model)
  end
end
