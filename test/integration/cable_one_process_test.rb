require "test_helper"
require "puma/configuration"

# The stations of an account hear each other in the memory of one process
# (config/cable.yml). A second Puma worker would be a second memory: half of an
# account's stations would not hear the other half, and nothing would say so.
# Whoever gives Puma workers meets this first.
class CableOneProcessTest < ActiveSupport::TestCase
  REMEDY = "production's cable passes messages inside one process: put solid_cable back in config/cable.yml " \
    "(docs/stations.md says what that costs) before Puma is given workers"

  test "production's cable passes messages inside the web process" do
    assert_equal "async", Rails.application.config_for(:cable, env: "production")[:adapter]
  end

  test "so config/puma.rb starts no workers" do
    assert_equal 0, puma.options[:workers], REMEDY
  end

  test "and the deploy does not ask for any" do
    assert_no_match(/WEB_CONCURRENCY/, Rails.root.join("config/deploy.yml").read, REMEDY)
    assert_no_match(/WEB_CONCURRENCY/, Rails.root.join("Dockerfile").read, REMEDY)
  end

  test "which this test would see: a deploy that asks for two is read as two" do
    assert_equal 2, puma("WEB_CONCURRENCY" => "2").options[:workers]
  end

  private
    # config/puma.rb as Puma reads it, with `asked` in place of the environment Puma takes its defaults from.
    def puma(asked = {})
      Puma::Configuration.new({ config_files: [ Rails.root.join("config/puma.rb").to_s ] }, {}, asked).tap(&:clamp)
    end
end
