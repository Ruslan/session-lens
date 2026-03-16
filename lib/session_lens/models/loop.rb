# frozen_string_literal: true

class Loop
  attr_accessor :messages, :tool_calls, :tokens_prompt, :tokens_completion, :tokens_prompt_cached,
                :duration_total, :duration_generation, :status, :total_cost

  def initialize(messages:, duration_total: 0.0, status: 'completed')
    @messages = Collection.new(messages)
    # Get unique tool calls (some might be shared between assistant call and tool result message)
    @tool_calls = Collection.new(@messages.flat_map(&:tool_calls).uniq)
    @duration_total = duration_total
    @status = status

    assistant_msgs = @messages.select { |m| m.role == 'assistant' }
    @total_cost = assistant_msgs.sum(&:cost)
    @tokens_prompt = assistant_msgs.sum { |m| m.raw_info.dig('tokens', 'input').to_i }
    @tokens_completion = assistant_msgs.sum { |m| m.raw_info.dig('tokens', 'output').to_i }
    @tokens_prompt_cached = assistant_msgs.sum { |m| m.raw_info.dig('tokens', 'cache', 'read').to_i }
    @duration_generation = assistant_msgs.sum(&:duration_generation)
  end
end
