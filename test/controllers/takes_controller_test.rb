require "test_helper"

class TakesControllerTest < ActionDispatch::IntegrationTest
  UID = "0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11".freeze

  setup { @user = users(:owner) }

  test "everything needs a sign-in, and says so as JSON" do
    get takes_path
    assert_response :unauthorized
    assert_equal "Sign in to save sessions and open them again.", response.parsed_body["error"]

    post takes_path, params: { uid: UID, audio: wav }
    assert_response :unauthorized

    get take_path(UID)
    assert_response :unauthorized
    assert_equal 0, Take.count
  end

  test "create keeps the audio and index lists what the account has" do
    sign_in_as(@user)

    assert_difference -> { @user.takes.count }, +1 do
      post takes_path, params: { uid: UID, audio: wav }
    end
    assert_response :created
    assert_equal({ "uid" => UID }, response.parsed_body)

    get takes_path
    assert_equal({ "takes" => [ UID ] }, response.parsed_body)
  end

  test "create keeps the audio without a job that reads it through again" do
    sign_in_as(@user)

    assert_no_enqueued_jobs only: ActiveStorage::AnalyzeJob do
      post takes_path, params: { uid: UID, audio: wav }
    end
    assert_response :created
    assert_equal "audio/x-wav", @user.takes.sole.audio.content_type
  end

  test "create again with the same uid changes nothing" do
    sign_in_as(@user)
    post takes_path, params: { uid: UID, audio: wav }

    assert_no_difference -> { Take.count } do
      post takes_path, params: { uid: UID, audio: wav }
    end
    assert_response :ok
    assert_equal({ "uid" => UID }, response.parsed_body)
  end

  test "create refuses what is not a take" do
    sign_in_as(@user)

    assert_no_difference -> { Take.count } do
      post takes_path, params: { uid: UID }
      assert_response :unprocessable_entity
      assert_equal "Audio must be attached", response.parsed_body["error"]

      post takes_path, params: { uid: UID, audio: "not a file" }
      assert_response :unprocessable_entity

      post takes_path, params: { uid: UID, audio: fixture_file_upload("not_audio.txt", "text/plain") }
      assert_response :unprocessable_entity
      assert_equal "Audio must be a WAV file", response.parsed_body["error"]

      post takes_path, params: { uid: "../etc", audio: wav }
      assert_response :unprocessable_entity
      assert_equal "Uid is not a take's id", response.parsed_body["error"]

      post takes_path, params: { audio: wav }
      assert_response :unprocessable_entity
    end
  end

  test "show hands the audio back as it was uploaded" do
    sign_in_as(@user)
    post takes_path, params: { uid: UID, audio: wav }

    get take_path(UID)
    assert_response :success
    assert_equal "audio/wav", response.media_type
    assert_equal file_fixture("tone.wav").binread, response.body
    assert_equal ActiveStorage::Blob.service.path_for(@user.takes.find_by!(uid: UID).audio.key), controller.response.stream.to_path
  end

  test "show cannot reach another account's take, or one that is not there" do
    sign_in_as(users(:other))
    post takes_path, params: { uid: UID, audio: wav }

    sign_in_as(@user)
    get take_path(UID)
    assert_response :not_found
    assert_equal "The audio of that take is not in your account.", response.parsed_body["error"]

    get takes_path
    assert_equal [], response.parsed_body["takes"]
  end

  private
    def wav
      fixture_file_upload("tone.wav", "audio/wav")
    end
end
