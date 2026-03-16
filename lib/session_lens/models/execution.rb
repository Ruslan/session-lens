# frozen_string_literal: true

class Execution
  attr_accessor :id, :title, :loop, :system_prompt, :agent_model

  def initialize(id:, title:, loop:, system_prompt: nil, agent_model: nil)
    @id = id
    @title = title
    @loop = loop
    @system_prompt = system_prompt
    @agent_model = agent_model
  end
end
