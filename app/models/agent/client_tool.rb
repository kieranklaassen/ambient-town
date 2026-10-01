# A tool that lives in the browser. The model is told its name, description and JSON Schema
# exactly as the browser sent them, and its calls go back to the browser to be carried out.
class Agent::ClientTool < RubyLLM::Tool
  NAME = /\A[a-zA-Z0-9_.-]{1,64}\z/
  NO_ARGUMENTS = { "type" => "object", "properties" => {} }.freeze

  attr_reader :name, :description, :parameters_schema

  def self.well_formed?(definition)
    definition.is_a?(Hash) &&
      definition["name"].is_a?(String) && NAME.match?(definition["name"]) &&
      (definition["description"].nil? || definition["description"].is_a?(String)) &&
      (definition["input_schema"].nil? || definition["input_schema"].is_a?(Hash))
  end

  def initialize(definition)
    @name = definition["name"]
    @description = definition["description"].to_s
    @parameters_schema = definition["input_schema"] || NO_ARGUMENTS
  end

  def execute(**)
    raise NotImplementedError, "#{name} runs in the browser, never on the server"
  end
end
