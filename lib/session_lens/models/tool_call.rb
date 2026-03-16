# frozen_string_literal: true

class ToolCall
  attr_accessor :function_name, :is_success, :duration, :arguments, :output, :call_id

  def initialize(function_name: nil, is_success: true, duration: 0.0, arguments: nil, output: nil, call_id: nil)
    @function_name = function_name
    @is_success = is_success
    @duration = duration
    @arguments = arguments
    @output = output
    @call_id = call_id
  end
end
