ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"
require_relative "test_helpers/session_test_helper"
require_relative "test_helpers/agent_test_helper"
require_relative "test_helpers/soundcloud_test_helper"
require_relative "test_helpers/object_store_test_helper"

# The parallel workers share one Vite build. Left to build on demand, each starts its own and
# some read the manifest while another is rewriting it. So build here, before they fork.
ViteRuby.commands.build if ViteRuby.config.auto_build

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Add more helper methods to be used by all tests here...
  end
end
