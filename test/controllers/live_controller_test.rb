require "test_helper"
require "test_helpers/desktop_build_test_helper"

class LiveControllerTest < ActionDispatch::IntegrationTest
  include DesktopBuildTestHelper

  setup { @user = users(:owner) }

  test "index renders the live page with the user's samples newest first" do
    sign_in_as(@user)
    older = create_sample("Older")
    newer = create_sample("Newer")
    newer.update!(created_at: older.created_at + 1.minute)

    get root_path

    assert_response :success
    props = inertia_props
    assert_equal "live/index", props["component"]
    names = props["props"]["samples"].map { |s| s["name"] }
    assert_equal %w[Newer Older], names
    assert props["props"]["samples"].all? { |s| s["url"].present? }
  end

  test "index does not leak other users' samples" do
    other_sample = nil
    sign_in_as(users(:other))
    other_sample = create_sample("Not yours", user: users(:other))

    sign_in_as(@user)
    get root_path

    names = inertia_props["props"]["samples"].map { |s| s["name"] }
    assert_not_includes names, other_sample.name
  end

  test "index says whether the agent has a key to answer with, whose it is, and which model would" do
    sign_in_as(User.owner)

    get root_path
    assert_equal({ "available" => false, "model" => "claude-sonnet-5-5", "key" => { "source" => nil, "hint" => nil } }, inertia_props["props"]["agent"])

    with_ruby_llm(anthropic_api_key: "test-key") { get root_path }
    assert_equal({ "available" => true, "model" => "claude-sonnet-5-5", "key" => { "source" => "server", "hint" => nil } }, inertia_props["props"]["agent"])
  end

  test "index says the agent runs on the account's own key, with how it ends and never the key" do
    Agent::Key.keep(user: @user, api_key: "sk-ant-api03-made-up-for-the-tests-0001")
    sign_in_as(@user)

    get root_path

    assert_equal({ "available" => true, "model" => "claude-sonnet-5-5", "key" => { "source" => "account", "hint" => "…0001" } }, inertia_props["props"]["agent"])
    assert_no_match "made-up", response.body
  end

  test "index shows a visitor and another account nothing of an account's key" do
    Agent::Key.keep(user: @user, api_key: "sk-ant-api03-made-up-for-the-tests-0001")
    nobodys = { "available" => false, "model" => "claude-sonnet-5-5", "key" => { "source" => nil, "hint" => nil } }

    get root_path
    assert_equal nobodys, inertia_props["props"]["agent"]

    sign_in_as users(:other)
    get root_path
    assert_equal nobodys, inertia_props["props"]["agent"]
  end

  test "index opens for anyone, with no library and no account" do
    create_sample("Yours")

    get root_path

    assert_response :success
    props = inertia_props["props"]
    assert_equal [], props["samples"]
    assert_nil props["account"]
    assert_not cookies[:session_id].present?
  end

  test "index is behind the login page when the app is the owner's alone, and opens for its owner" do
    with_owner_only do
      get root_path
      assert_redirected_to new_session_path

      sign_in_as(@user)
      get root_path
      assert_redirected_to new_session_path

      sign_in_as(User.owner)
      get root_path
      assert_response :success
    end
  end

  test "the app is open to visitors unless the environment says otherwise" do
    assert_not Rails.configuration.x.owner_only.present?
  end

  test "index says who is signed in" do
    sign_in_as(@user)

    get root_path

    assert_equal({ "email" => @user.email_address, "name" => "Sam", "id" => @user.public_id, "invites" => false }, inertia_props["props"]["account"])
  end

  test "index says where the desktop app is downloaded, once there is one" do
    announce_build(OTHER_IMAGE)
    get root_path
    assert_nil inertia_props["props"]["desktopApp"]

    publish_build
    get root_path
    assert_equal({ "url" => "/download" }, inertia_props["props"]["desktopApp"])
  end

  test "index offers no download for the archive a copy of the app updates from" do
    publish_update
    get root_path
    assert_nil inertia_props["props"]["desktopApp"]

    publish_build
    get root_path
    assert_equal({ "url" => "/download" }, inertia_props["props"]["desktopApp"])
  end

  private
    def create_sample(name, user: @user)
      sample = user.samples.new(name: name)
      sample.audio_file.attach(
        io: File.open(Rails.root.join("test/fixtures/files/tone.wav")),
        filename: "tone.wav",
        content_type: "audio/wav"
      )
      sample.save!
      sample
    end
end
