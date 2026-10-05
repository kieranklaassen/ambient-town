require "test_helper"
require "test_helpers/desktop_build_test_helper"

class DesktopBuildsControllerTest < ActionDispatch::IntegrationTest
  include DesktopBuildTestHelper

  setup { @owner = User.owner }

  test "the published file is handed to anyone, under its own name" do
    build = publish_build

    get desktop_build_path(build)

    assert_response :success
    assert_equal IMAGE, response.body
    assert_equal "application/x-apple-diskimage", response.media_type
    assert_match(/attachment; filename="Ambient-Town-mac-universal.dmg"/, response.headers["Content-Disposition"])
  end

  test "behind the server that stands in front in production, that server is handed the file to send" do
    build = publish_build

    get desktop_build_path(build), headers: { "X-Sendfile-Type" => "X-Sendfile" }

    assert_response :success
    assert_equal build.path.to_s, response.headers["X-Sendfile"]
    assert_equal "identity", response.headers["Content-Encoding"]
    assert_empty response.body
    assert_match(/attachment; filename="Ambient-Town-mac-universal.dmg"/, response.headers["Content-Disposition"])
  end

  test "asked for the headers alone, the file's length is told, and that a part of it can be asked for" do
    build = publish_build

    head desktop_build_path(build), headers: { "X-Sendfile-Type" => "X-Sendfile" }

    assert_response :success
    assert_equal build.byte_size.to_s, response.headers["Content-Length"]
    assert_equal "bytes", response.headers["Accept-Ranges"]
    assert_equal "identity", response.headers["Content-Encoding"]
  end

  test "the file is behind early access, and the password leads to the page that offers it" do
    build = publish_build

    with_early_access do
      get desktop_build_path(build)
      assert_redirected_to new_early_access_path

      post early_access_path, params: { password: "let me in" }
      assert_redirected_to download_url

      get desktop_build_path(build)
      assert_response :success
      assert_equal IMAGE, response.body
    end
  end

  test "with the login page in front of everything, the file needs the sign-in too" do
    build = publish_build

    with_owner_only do
      get desktop_build_path(build)
      assert_response :unauthorized

      sign_in_as(@owner)
      get desktop_build_path(build)
      assert_response :success
    end
  end

  test "a build that is still arriving, or was replaced, leads to the page" do
    arriving = announce_build

    get desktop_build_path(arriving)
    assert_redirected_to download_path

    get desktop_build_path(arriving.id + 100)
    assert_redirected_to download_path
  end

  test "publishing needs a sign-in, and says so as JSON" do
    post desktop_builds_path, params: announcement, as: :json
    assert_response :unauthorized

    put file_desktop_build_path(1, offset: 0), params: IMAGE, headers: octets
    assert_response :unauthorized
    assert_equal 0, DesktopBuild.count
  end

  test "a machine whose sign-in has ended is told to sign in again, not to reload a page" do
    token = device_token
    delete device_path, headers: bearer(token)

    with_forgery_protection do
      post desktop_builds_path, params: announcement, headers: bearer(token), as: :json
      assert_response :unauthorized
      assert_equal AccountEndpoint::SIGN_IN, response.parsed_body["error"]

      put file_desktop_build_path(1, offset: 0), params: IMAGE, headers: octets.merge(bearer(token))
      assert_response :unauthorized

      post desktop_builds_path, params: announcement, as: :json
      assert_response :unprocessable_entity
      assert_match(/out of date/, response.parsed_body["error"])
    end
    assert_equal 0, DesktopBuild.count
  end

  test "only the owner's account publishes" do
    sign_in_as(users(:other))

    post desktop_builds_path, params: announcement, as: :json

    assert_response :forbidden
    assert_equal DesktopBuildsController::OWNER_ONLY, response.parsed_body["error"]
    assert_equal 0, DesktopBuild.count
  end

  test "the owner's machine announces a build with its token and sends it in slices" do
    headers = bearer(device_token)

    post desktop_builds_path, params: announcement, headers: headers, as: :json
    assert_response :created
    build = DesktopBuild.sole
    assert_equal({ "id" => build.id, "status" => "receiving", "bytes_received" => 0, "url" => "/desktop_builds/#{build.id}" },
      response.parsed_body.slice("id", "status", "bytes_received", "url"))

    put file_desktop_build_path(build, offset: 0), params: IMAGE[0, 20_000], headers: headers.merge(octets)
    assert_response :success
    assert_equal 20_000, response.parsed_body["bytes_received"]
    assert_equal "receiving", response.parsed_body["status"]

    put file_desktop_build_path(build, offset: 20_000), params: IMAGE[20_000..], headers: headers.merge(octets)
    assert_response :success
    assert_equal "published", response.parsed_body["status"]
    assert response.parsed_body["published_at"].present?

    get desktop_build_path(build)
    assert_equal IMAGE, response.body
  end

  test "announcing with early access on needs no password from the owner's machine" do
    with_early_access do
      post desktop_builds_path, params: announcement, headers: bearer(device_token), as: :json
      assert_response :created
    end
  end

  test "an announcement with something wrong in it is refused in words" do
    sign_in_as(@owner)

    post desktop_builds_path, params: announcement(filename: "app.zip", arch: "ppc"), as: :json

    assert_response :unprocessable_entity
    assert_match(/\.dmg file/, response.parsed_body["error"])
    assert_match(/universal, arm64 or x64/, response.parsed_body["error"])
  end

  test "announcing the same file again answers with where the server is" do
    sign_in_as(@owner)
    post desktop_builds_path, params: announcement, as: :json
    build = DesktopBuild.sole
    put file_desktop_build_path(build, offset: 0), params: IMAGE[0, 20_000], headers: octets

    assert_no_difference -> { DesktopBuild.count } do
      post desktop_builds_path, params: announcement, as: :json
    end

    assert_response :ok
    assert_equal 20_000, response.parsed_body["bytes_received"]
  end

  test "a slice out of step is told where to carry on, and one sent twice is taken as written" do
    sign_in_as(@owner)
    build = announce_build
    put file_desktop_build_path(build, offset: 0), params: IMAGE[0, 20_000], headers: octets

    put file_desktop_build_path(build, offset: 30_000), params: IMAGE[30_000, 10_000], headers: octets
    assert_response :conflict
    assert_equal 20_000, response.parsed_body["bytes_received"]

    put file_desktop_build_path(build, offset: 0), params: IMAGE[0, 20_000], headers: octets
    assert_response :success
    assert_equal 20_000, response.parsed_body["bytes_received"]
  end

  # The sender sends a slice again when it did not hear the answer. Of the last one that may be
  # because the server stopped once the slice was counted: nothing is left to send after it.
  test "the last slice sent again, where the file is whole and was never checked, has it checked" do
    sign_in_as(@owner)
    build = announce_build
    put file_desktop_build_path(build, offset: 0), params: IMAGE[0, 20_000], headers: octets
    File.binwrite build.path, IMAGE
    build.update_columns(bytes_received: IMAGE.bytesize)

    put file_desktop_build_path(build, offset: 20_000), params: IMAGE[20_000..], headers: octets
    assert_response :success
    assert_equal "published", response.parsed_body["status"]
    assert_equal build, DesktopBuild.latest

    wrong = announce_build(OTHER_IMAGE)
    File.binwrite wrong.path, IMAGE.first(OTHER_IMAGE.bytesize)
    wrong.update_columns(bytes_received: OTHER_IMAGE.bytesize)

    put file_desktop_build_path(wrong, offset: 10_000), params: OTHER_IMAGE[10_000..], headers: octets
    assert_response :unprocessable_entity
    assert_equal DesktopBuildsController::NOT_THE_FILE, response.parsed_body["error"]
    assert_equal [ build ], DesktopBuild.all.to_a
  end

  test "more than was announced, and a slice with no bytes, are refused" do
    sign_in_as(@owner)
    build = announce_build

    put file_desktop_build_path(build, offset: 40_000), params: IMAGE[0, 20_000], headers: octets
    assert_response :unprocessable_entity

    put file_desktop_build_path(build, offset: 0), params: "", headers: octets
    assert_response :unprocessable_entity
    assert_equal DesktopBuildsController::NO_LENGTH, response.parsed_body["error"]
    assert_equal 0, build.reload.bytes_received
  end

  test "bytes that are not the announced file are refused, and the build before is still offered" do
    sign_in_as(@owner)
    earlier = publish_build(OTHER_IMAGE)
    build = announce_build

    put file_desktop_build_path(build, offset: 0), params: IMAGE.reverse, headers: octets

    assert_response :unprocessable_entity
    assert_equal DesktopBuildsController::NOT_THE_FILE, response.parsed_body["error"]
    assert_equal [ earlier ], DesktopBuild.all.to_a
  end

  test "a slice for a build the server no longer has says to publish again" do
    sign_in_as(@owner)

    put file_desktop_build_path(404, offset: 0), params: IMAGE, headers: octets

    assert_response :not_found
    assert_match(/Publish it again/, response.parsed_body["error"])
  end

  private
    def octets
      { "Content-Type" => "application/octet-stream" }
    end

    def bearer(token)
      { "Authorization" => "Bearer #{token}" }
    end

    def with_forgery_protection
      previous, ActionController::Base.allow_forgery_protection = ActionController::Base.allow_forgery_protection, true
      yield
    ensure
      ActionController::Base.allow_forgery_protection = previous
    end

    def device_token
      post device_path, params: { email_address: @owner.email_address, password: "ambient-live" }, as: :json
      response.parsed_body["token"]
    end
end
