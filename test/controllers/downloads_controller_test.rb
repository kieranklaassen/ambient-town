require "test_helper"
require "test_helpers/desktop_build_test_helper"

class DownloadsControllerTest < ActionDispatch::IntegrationTest
  include DesktopBuildTestHelper

  test "the page offers the published build to anyone" do
    build = publish_build(notarized: true)

    get download_path

    assert_response :success
    props = inertia_props
    assert_equal "download/show", props["component"]
    assert_equal({ "url" => "/desktop_builds/#{build.id}", "filename" => "Ambient-Town-mac-universal.dmg", "byte_size" => IMAGE.bytesize,
      "version" => "0.1.0", "commit" => "1739dd4", "chips" => "Apple and Intel chips", "notarized" => true,
      "updates" => nil, "published_at" => build.published_at.iso8601 }, props["props"]["build"])
    assert_equal false, props["props"]["owner"]
  end

  test "the page says a build keeps itself up to date only when Apple has checked it and the site holds an update archive" do
    publish_build(notarized: true)
    get download_path
    assert_nil inertia_props["props"]["build"]["updates"]

    publish_update
    get download_path
    assert_equal "always", inertia_props["props"]["build"]["updates"]
  end

  test "a build Apple has not checked is not said to keep itself up to date, archive or not" do
    publish_build
    publish_update

    get download_path

    assert_nil inertia_props["props"]["build"]["updates"]
  end

  test "where the code stands in front of the app, the page says a copy updates itself while it is signed in" do
    publish_build(notarized: true)
    publish_update

    with_early_access do
      post early_access_path, params: { password: "let me in" }
      get download_path
      assert_equal "signed_in", inertia_props["props"]["build"]["updates"]

      with_mac_app_for_anyone do
        get download_path
        assert_equal "always", inertia_props["props"]["build"]["updates"]
      end
    end
  end

  test "on a site that is its owner's alone no copy is handed the archive, and the page says nothing of updates" do
    publish_build(notarized: true)
    publish_update

    with_owner_only do
      sign_in_as(User.owner)
      get download_path

      assert_response :success
      assert_nil inertia_props["props"]["build"]["updates"]
    end
  end

  test "with nothing published the page says so, and a build still arriving is not offered" do
    announce_build

    get download_path

    assert_response :success
    assert_nil inertia_props["props"]["build"]
  end

  test "the page offers the disk image, and never the update archive that was published after it" do
    image = publish_build
    publish_update

    get download_path

    assert_equal "/desktop_builds/#{image.id}", inertia_props["props"]["build"]["url"]
    assert_equal "Ambient-Town-mac-universal.dmg", inertia_props["props"]["build"]["filename"]
  end

  test "with an update archive alone there is nothing for the page to offer" do
    publish_update

    get download_path

    assert_response :success
    assert_nil inertia_props["props"]["build"]
  end

  test "the page knows the owner, to say how a build gets here" do
    sign_in_as(User.owner)
    get download_path
    assert_equal true, inertia_props["props"]["owner"]

    sign_in_as(users(:other))
    get download_path
    assert_equal false, inertia_props["props"]["owner"]
  end

  test "the page is behind early access, and the password leads back to it" do
    with_early_access do
      get download_path
      assert_redirected_to new_early_access_path

      post early_access_path, params: { password: "let me in" }
      assert_redirected_to download_url

      follow_redirect!
      assert_response :success
      assert_equal "download/show", inertia_props["component"]
    end
  end

  test "where the Mac app is for anyone, the page opens without the code, and the rest of the site does not" do
    build = publish_build

    with_early_access do
      with_mac_app_for_anyone do
        get download_path

        assert_response :success
        assert_equal "download/show", inertia_props["component"]
        assert_equal "/desktop_builds/#{build.id}", inertia_props["props"]["build"]["url"]
        assert_equal false, inertia_props["props"]["owner"]

        get invite_requests_path
        assert_redirected_to new_early_access_path
      end

      get download_path
      assert_redirected_to new_early_access_path
    end
  end

  test "with the login page in front of everything, the page is behind it too" do
    with_owner_only do
      get download_path
      assert_redirected_to new_session_path
    end
  end

  test "the Mac app is for nobody else on a site that is its owner's alone, whatever the switch says" do
    with_owner_only do
      with_mac_app_for_anyone do
        get download_path
        assert_redirected_to new_session_path

        with_early_access do
          get download_path
          assert_redirected_to new_early_access_path
        end
      end
    end
  end
end
