ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"
require_relative "test_helpers/session_test_helper"
require_relative "test_helpers/agent_test_helper"
require_relative "test_helpers/soundcloud_test_helper"
require_relative "test_helpers/object_store_test_helper"
require_relative "test_helpers/every_test_helper"

# The parallel workers share one Vite build. Left to build on demand, each starts its own and
# some read the manifest while another is rewriting it. So build here, before they fork.
ViteRuby.commands.build if ViteRuby.config.auto_build

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # A request a test makes ends when its answer's body is closed. One left open is ended
    # by the next request in the same process, which may be in another test, and takes with
    # it what that test keeps in Current. So it fails here, in the test that left it.
    teardown do
      assert_not Rails.application.executor.active?, "This test left a request open: close the body of what the app answered."
    end

    # Add more helper methods to be used by all tests here...
  end
end
