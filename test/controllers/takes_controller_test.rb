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

  test "the same take sent twice at once is in the account once, and neither upload is refused" do
    sign_in_as(@user)

    while_the_same_take_lands_from_elsewhere do
      post takes_path, params: { uid: UID, audio: wav }
    end

    assert_response :ok
    assert_equal({ "uid" => UID }, response.parsed_body)
    assert_equal 1, @user.takes.where(uid: UID).count
  end

  test "a take whose audio the disk would not take is not in the account, and is taken when sent again" do
    sign_in_as(@user)

    while_the_disk_takes_nothing do
      assert_no_difference -> { Take.count } do
        post takes_path, params: { uid: UID, audio: wav }
      end
      assert_response :insufficient_storage
      assert_equal AccountEndpoint::NOT_STORED, response.parsed_body["error"]
    end

    get takes_path
    assert_equal [], response.parsed_body["takes"]

    post takes_path, params: { uid: UID, audio: wav }
    assert_response :created
    get take_path(UID)
    assert_equal file_fixture("tone.wav").binread, response.body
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

  test "behind the server that stands in front in production, that server is handed the audio to send" do
    sign_in_as(@user)
    post takes_path, params: { uid: UID, audio: wav }

    get take_path(UID), headers: { "X-Sendfile-Type" => "X-Sendfile" }

    assert_response :success
    assert_equal ActiveStorage::Blob.service.path_for(@user.takes.find_by!(uid: UID).audio.key), response.headers["X-Sendfile"]
    assert_equal "identity", response.headers["Content-Encoding"]
    assert_equal "bytes", response.headers["Accept-Ranges"]
    assert_empty response.body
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

  test "a take whose file is gone from the disk is answered as one the account has not got, not with an error page" do
    sign_in_as(@user)
    post takes_path, params: { uid: UID, audio: wav }
    File.delete ActiveStorage::Blob.service.path_for(@user.takes.sole.audio.key)

    get take_path(UID)
    assert_response :not_found
    assert_equal "The audio of that take is not in your account.", response.parsed_body["error"]

    get take_path(UID), headers: { "X-Sendfile-Type" => "X-Sendfile" }
    assert_response :not_found
    assert_nil response.headers["X-Sendfile"]
  end

  test "with an object store, a take's audio is kept there and handed back from there as it was uploaded" do
    sign_in_as(@user)

    with_an_object_store do
      post takes_path, params: { uid: UID, audio: wav }
      assert_response :created
    end

    take = @user.takes.sole
    assert_equal "far", take.audio.blob.service_name
    assert_not File.exist?(ActiveStorage::Blob.service.path_for(take.audio.key))

    get take_path(UID)
    assert_response :success
    assert_equal "audio/wav", response.media_type
    assert_equal file_fixture("tone.wav").binread, response.body
    assert_equal file_fixture("tone.wav").size.to_s, response.headers["Content-Length"]
    assert_match(/\Aattachment; filename="#{UID}\.wav"/, response.headers["Content-Disposition"])

    get take_path(UID), headers: { "Range" => "bytes=44-143" }
    assert_response :partial_content
    assert_equal file_fixture("tone.wav").binread.byteslice(44, 100), response.body
  end

  test "a take the store would not take is not in the account, and one the store has lost is answered as not there" do
    sign_in_as(@user)

    with_an_object_store do
      while_the_store_is_out_of_reach do
        assert_no_difference -> { Take.count } do
          post takes_path, params: { uid: UID, audio: wav }
        end
        assert_response :insufficient_storage
        assert_equal AccountEndpoint::NOT_STORED, response.parsed_body["error"]
      end

      post takes_path, params: { uid: UID, audio: wav }
      assert_response :created

      while_the_store_is_out_of_reach do
        get take_path(UID)
        assert_response :service_unavailable
        assert_equal ObjectStore::UNREACHABLE, response.parsed_body["error"]
      end

      take = @user.takes.sole
      take.audio.service.delete take.audio.key
      get take_path(UID)
      assert_response :not_found
      assert_equal "The audio of that take is not in your account.", response.parsed_body["error"]
    end
  end

  test "a take that went to the store is out of reach, and says so, while the store's settings are not all there" do
    sign_in_as(@user)
    with_an_object_store { post takes_path, params: { uid: UID, audio: wav } }
    # As the row stands on a server whose store is R2, started again with only some of its settings, or none.
    @user.takes.sole.audio.blob.update_column :service_name, "r2"

    get take_path(UID)

    assert_response :service_unavailable
    assert_equal ObjectStore::UNREACHABLE, response.parsed_body["error"]
  end

  private
    def wav
      fixture_file_upload("tone.wav", "audio/wav")
    end

    # As with the disk full: the row is written, and the bytes that follow it are not.
    def while_the_disk_takes_nothing
      disk = ActiveStorage::Blob.service
      disk.define_singleton_method(:upload) { |*, **| raise Errno::ENOSPC }
      yield
    ensure
      disk.singleton_class.send(:remove_method, :upload)
    end

    # Another upload of the same take goes in right after the request's first look for it.
    def while_the_same_take_lands_from_elsewhere
      landed = false
      looks = ActiveSupport::Notifications.subscribe("sql.active_record") do |event|
        next if landed || !event.payload[:sql].include?('FROM "takes"')

        landed = true
        @user.takes.new(uid: UID).tap { |take| take.audio.attach(io: file_fixture("tone.wav").open, filename: "#{UID}.wav", content_type: "audio/wav") }.save!
      end
      yield
    ensure
      ActiveSupport::Notifications.unsubscribe(looks)
    end
end
