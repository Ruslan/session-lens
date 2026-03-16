# frozen_string_literal: true

class Message
  attr_accessor :role, :created_at, :content, :reasoning_content, :tool_calls,
                :duration_generation, :duration_thinking, :ttft, :tps, :cumulative_duration,
                :raw_info, :cost, :finish_reason, :tokens_input, :tokens_output, :tokens_cached

  def initialize(role:, created_at:, content:, cost: 0.0, reasoning: '', tool_calls: [], raw_info: {},
                 finish_reason: nil)
    @role = role
    @created_at = created_at
    @content = content
    @cost = cost
    @reasoning_content = reasoning
    @tool_calls = Collection.new(tool_calls)
    @raw_info = raw_info
    @duration_generation = 0.0
    @duration_thinking = 0.0
    @cumulative_duration = 0.0
    @finish_reason = finish_reason
    @tokens_input = 0
    @tokens_output = 0
    @tokens_cached = 0
  end
end
