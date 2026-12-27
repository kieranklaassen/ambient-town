require "test_helper"

# A page left open across a deploy asks with the version of the build it came from.
class StalePageTest < ActionDispatch::IntegrationTest
  # Inertia's client leaves out the load for a router.reload that is told the new version too.
  # What takes the version out overrides a private method of the gem (StalePagesLoadAfresh).
  test "a page from an older build is told to load afresh, and not the version its client would skip that for" do
    get root_path, headers: { "X-Inertia" => "true", "X-Inertia-Version" => "an-older-build" }

    assert_response :conflict
    assert_equal root_url, response.headers["X-Inertia-Location"]
    assert_nil response.headers["X-Inertia-Version"]
  end
end
