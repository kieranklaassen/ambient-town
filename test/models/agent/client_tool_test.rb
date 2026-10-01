require "test_helper"

class Agent::ClientToolTest < ActiveSupport::TestCase
  test "describes itself to the provider in the browser's own words" do
    schema = { "type" => "object", "properties" => { "name" => { "type" => "string" } }, "required" => [ "name" ] }
    tool = Agent::ClientTool.new("name" => "create_sound", "description" => "Add a sound.", "input_schema" => schema)

    assert_equal({ name: "create_sound", description: "Add a sound.", input_schema: schema },
      RubyLLM::Protocols::Anthropic::Tools.function_for(tool))
  end

  test "takes no arguments when the browser gives no schema" do
    tool = Agent::ClientTool.new("name" => "undo")

    assert_equal({ "type" => "object", "properties" => {} }, tool.parameters_schema)
    assert_equal "", tool.description
  end

  test "never runs on the server" do
    tool = Agent::ClientTool.new("name" => "clear_field")

    assert_raises(NotImplementedError) { tool.execute }
    assert_raises(NotImplementedError) { tool.call(confirm: true) }
  end
end
