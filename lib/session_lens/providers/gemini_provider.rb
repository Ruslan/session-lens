# frozen_string_literal: true

# --- Provider for Gemini CLI Format ---
class GeminiProvider
  def self.detect(json)
    json.is_a?(Array) && json.all? { |m| m.key?('role') && m.key?('parts') }
  rescue StandardError
    false
  end

  def self.parse(json)
    messages = []
    id = "gemini-session-#{Time.now.to_i}"
    title = 'Gemini CLI Session'

    # We need to track pending tool calls to match them with responses
    # because Gemini CLI stores them in separate messages
    pending_tool_calls = {}

    json.each do |m|
      role = m['role']
      role = 'assistant' if role == 'model'

      text_content = []
      thought_content = []
      tcs = []
      is_tool_response_msg = false

      (m['parts'] || []).each do |part|
        text_content << part['text'] if part['text']

        if part['thoughtSignature'] || part['thought']
          # If we have actual thought text, use it. Otherwise, show signature for research.
          thought_content << (part['thought'] || "Thought (Signature: #{part['thoughtSignature'][0..10]}...)")
        end

        if part['functionCall']
          fc = part['functionCall']
          tc = ToolCall.new(
            function_name: fc['name'],
            is_success: true,
            arguments: fc['args'],
            call_id: "pending_#{fc['name']}",
            duration: 0.0
          )
          tcs << tc
          pending_tool_calls[tc.call_id] = tc
        end

        next unless part['functionResponse']

        is_tool_response_msg = true
        fr = part['functionResponse']
        call_id = fr['id']

        # Try to find the matching call
        # Gemini CLI sometimes uses the name as a link if ID is missing
        matching_call = pending_tool_calls[call_id] || pending_tool_calls["pending_#{fr['name']}"]

        output_text = fr.dig('response', 'output') || fr['response'].to_json

        if matching_call
          matching_call.output = output_text
          matching_call.call_id = call_id # Update with real ID
          pending_tool_calls.delete(call_id)
          pending_tool_calls.delete("pending_#{fr['name']}")
        end

        # Create a TOOL message for the template
        messages << Message.new(
          role: 'tool',
          created_at: Time.now,
          content: output_text,
          tool_calls: matching_call ? [matching_call] : [],
          raw_info: {}
        )
      end

      # Skip if it was just a tool response (already handled)
      # or if it's an empty user message (common in Gemini exports)
      next if is_tool_response_msg

      content = text_content.join("\n").strip
      reasoning = thought_content.join("\n").strip

      next if content.empty? && reasoning.empty? && tcs.empty? && role == 'user'

      messages << Message.new(
        role: role,
        created_at: Time.now,
        content: content,
        reasoning: reasoning,
        cost: 0.0,
        tool_calls: tcs,
        raw_info: {}
      )
    end

    l = Loop.new(messages: messages, duration_total: 0.0)
    agent_model = Struct.new(:name).new('Gemini')
    Execution.new(id: id, title: title, loop: l, agent_model: agent_model)
  end
end
