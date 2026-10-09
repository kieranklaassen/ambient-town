require "test_helper"

class LibrarySoundsControllerTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  SIGNED_OUT = "Sign in to use your library."
  NOT_THERE = "That sound is not in your library. It may have been deleted already."

  setup do
    @user = users(:owner)
    sign_in_as(@user)
  end

  test "signed out, every action says so as JSON in the library's own words, and nothing is kept or removed" do
    sample = add("Pad")
    sign_out

    [ -> { get library_sounds_path },
      -> { post library_sounds_path, params: { name: "Other", audio: wav } },
      -> { get audio_library_sound_path(sample) },
      -> { delete library_sound_path(sample) }
    ].each do |ask|
      assert_no_difference -> { Sample.count } do
        ask.call
      end
      assert_response :unauthorized
      assert_equal SIGNED_OUT, response.parsed_body["error"]
    end
  end

  test "the list is the account's own sounds, newest first, each with where its audio is asked for" do
    travel_to(2.minutes.ago) { add("Older") }
    newer = add("Newer")
    sign_in_as(users(:other))
    add("Theirs")
    sign_in_as(@user)

    get library_sounds_path

    assert_response :success
    assert_equal %w[ Newer Older ], response.parsed_body["samples"].pluck("name")
    assert_equal({ "id" => newer.id, "name" => "Newer", "bytes" => file_fixture("tone.wav").size, "type" => "audio/x-wav",
                   "url" => "/library/#{newer.id}/audio" }, response.parsed_body["samples"].first)
  end

  test "the Rails page lists each sound at the same address" do
    sample = add("Pad")

    get root_path

    assert_equal [ { "id" => sample.id, "name" => "Pad", "bytes" => file_fixture("tone.wav").size, "type" => "audio/x-wav",
                     "url" => "/library/#{sample.id}/audio" } ], inertia_props["props"]["samples"]
  end

  test "a sound is added with a file, and the answer is the sound and the list as it now stands" do
    add("First")

    assert_difference -> { @user.samples.count }, +1 do
      post library_sounds_path, params: { name: "Second", audio: wav }
    end

    assert_response :created
    sample = @user.samples.order(:id).last
    assert_equal "Second", sample.name
    assert_equal "/library/#{sample.id}/audio", response.parsed_body.dig("sample", "url")
    assert_equal %w[ Second First ], response.parsed_body["samples"].pluck("name")
  end

  test "a sound sent without a name is called what its file is called" do
    post library_sounds_path, params: { audio: wav }

    assert_response :created
    assert_equal "tone", response.parsed_body.dig("sample", "name")
  end

  test "what is not an uploaded audio file is refused in a sentence, another account's file least of all" do
    theirs = users(:other).samples.create!(name: "Theirs", audio_file: wav)

    assert_no_difference -> { Sample.count } do
      post library_sounds_path, params: { name: "No file" }
      assert_response :unprocessable_entity
      assert_equal "Audio file must be attached", response.parsed_body["error"]

      post library_sounds_path, params: { name: "Words", audio: "not a file" }
      assert_response :unprocessable_entity

      post library_sounds_path, params: { name: "Theirs", audio: theirs.audio_file.signed_id }
      assert_response :unprocessable_entity

      post library_sounds_path, params: { name: "Text", audio: fixture_file_upload("not_audio.txt", "text/plain") }
      assert_response :unprocessable_entity
      assert_equal "Audio file must be an audio file (wav, mp3, m4a, flac, ogg, or aiff)", response.parsed_body["error"]
    end
  end

  test "a sound's audio is handed back as the file it is, under its own name and kind" do
    sample = add("Pad")

    get audio_library_sound_path(sample)

    assert_response :success
    assert_equal "audio/x-wav", response.media_type
    assert_match(/\Aattachment; filename="tone\.wav"/, response.headers["Content-Disposition"])
    assert_equal file_fixture("tone.wav").binread, response.body
    assert_equal ActiveStorage::Blob.service.path_for(sample.audio_file.key), controller.response.stream.to_path
  end

  test "behind the server that stands in front in production, that server is handed the audio to send" do
    sample = add("Pad")

    get audio_library_sound_path(sample), headers: { "X-Sendfile-Type" => "X-Sendfile" }

    assert_response :success
    assert_equal ActiveStorage::Blob.service.path_for(sample.audio_file.key), response.headers["X-Sendfile"]
    assert_equal "identity", response.headers["Content-Encoding"]
    assert_empty response.body
  end

  test "another account's sound is not reached, listed or deleted, and neither is one that is not there" do
    sign_in_as(users(:other))
    theirs = add("Theirs")
    sign_in_as(@user)

    get audio_library_sound_path(theirs)
    assert_response :not_found
    assert_equal NOT_THERE, response.parsed_body["error"]

    assert_no_difference -> { Sample.count } do
      delete library_sound_path(theirs)
    end
    assert_response :not_found

    get audio_library_sound_path(id: 0)
    assert_response :not_found
  end

  test "a sound whose file is gone from the disk is answered as one the library has not got" do
    sample = add("Pad")
    File.delete ActiveStorage::Blob.service.path_for(sample.audio_file.key)

    get audio_library_sound_path(sample)

    assert_response :not_found
    assert_equal NOT_THERE, response.parsed_body["error"]
  end

  test "a sound is taken out, and the answer is the list without it" do
    keep, drop = add("Keep"), add("Drop")

    assert_difference -> { @user.samples.count }, -1 do
      delete library_sound_path(drop)
    end

    assert_response :success
    assert_equal [ keep.id ], response.parsed_body["samples"].pluck("id")
  end

  test "the desktop app asks with its token, and needs no forgery token for it" do
    sign_out
    bearer = { "Authorization" => "Bearer #{@user.sessions.create!.device_token}" }

    with_forgery_protection do
      post library_sounds_path, params: { name: "From the app", audio: wav }, headers: bearer
      assert_response :created
      id = response.parsed_body.dig("sample", "id")

      get library_sounds_path, headers: bearer
      assert_equal [ "From the app" ], response.parsed_body["samples"].pluck("name")

      get audio_library_sound_path(id: id), headers: bearer
      assert_equal file_fixture("tone.wav").binread, response.body

      delete library_sound_path(id: id), headers: bearer
      assert_response :success
      assert_equal [], response.parsed_body["samples"]
    end
  end

  test "a sound whose audio the disk would not take is not in the library, and is taken when sent again" do
    while_the_disk_takes_nothing do
      assert_no_difference -> { Sample.count } do
        post library_sounds_path, params: { name: "Pad", audio: wav }
      end
      assert_response :insufficient_storage
      assert_equal AccountEndpoint::NOT_STORED, response.parsed_body["error"]
    end

    post library_sounds_path, params: { name: "Pad", audio: wav }
    assert_response :created
  end

  # With an object store set up ----------------------------------------------------------

  test "with an object store, a new sound's audio is kept there and handed back from there, with its length" do
    sample = with_an_object_store { add("Far") }

    assert_equal "far", sample.audio_file.blob.service_name
    assert_not File.exist?(ActiveStorage::Blob.service.path_for(sample.audio_file.key))

    get audio_library_sound_path(sample)

    assert_response :success
    assert_equal file_fixture("tone.wav").binread, response.body
    assert_equal file_fixture("tone.wav").size.to_s, response.headers["Content-Length"]
    assert_equal "audio/x-wav", response.media_type
    assert_equal "bytes", response.headers["Accept-Ranges"]
    assert_equal "identity", response.headers["Content-Encoding"]
    assert_match(/\Aattachment; filename="tone\.wav"/, response.headers["Content-Disposition"])
    assert_nil response.headers["X-Sendfile"]
  end

  test "a sound kept on the disk before the store was set up is still sent from the disk, and one kept after from the store" do
    before = add("Before")
    after = with_an_object_store { add("After") }

    with_an_object_store do
      get audio_library_sound_path(before)
      assert_equal ActiveStorage::Blob.service.path_for(before.audio_file.key), controller.response.stream.to_path

      get audio_library_sound_path(after)
      assert_equal file_fixture("tone.wav").binread, response.body
    end

    # And the other way round: the settings taken away again, what is in the store is still asked of it.
    get audio_library_sound_path(after)
    assert_equal file_fixture("tone.wav").binread, response.body
  end

  test "a part of a sound in the store is sent as that part, and one past its end is refused with its length" do
    sample = with_an_object_store { add("Far") }
    bytes = file_fixture("tone.wav").binread

    get audio_library_sound_path(sample), headers: { "Range" => "bytes=100-199" }
    assert_response :partial_content
    assert_equal bytes.byteslice(100, 100), response.body
    assert_equal "bytes 100-199/#{bytes.bytesize}", response.headers["Content-Range"]
    assert_equal "100", response.headers["Content-Length"]

    get audio_library_sound_path(sample), headers: { "Range" => "bytes=#{bytes.bytesize - 10}-" }
    assert_response :partial_content
    assert_equal bytes.byteslice(-10, 10), response.body

    get audio_library_sound_path(sample), headers: { "Range" => "bytes=#{bytes.bytesize}-" }
    assert_response :range_not_satisfiable
    assert_equal "bytes */#{bytes.bytesize}", response.headers["Content-Range"]

    # Several parts at once are answered with the whole file.
    get audio_library_sound_path(sample), headers: { "Range" => "bytes=0-9,20-29" }
    assert_response :success
    assert_equal bytes, response.body
  end

  test "a store that cannot be reached keeps nothing and says so, and a fetch says to try again" do
    with_an_object_store do
      while_the_store_is_out_of_reach do
        assert_no_difference -> { Sample.count } do
          post library_sounds_path, params: { name: "Far", audio: wav }
        end
        assert_response :insufficient_storage
        assert_equal AccountEndpoint::NOT_STORED, response.parsed_body["error"]
      end

      sample = add("Far")
      while_the_store_is_out_of_reach do
        get audio_library_sound_path(sample)
        assert_response :service_unavailable
        assert_equal ObjectStore::UNREACHABLE, response.parsed_body["error"]
      end

      sample.audio_file.service.delete sample.audio_file.key
      get audio_library_sound_path(sample)
      assert_response :not_found
      assert_equal NOT_THERE, response.parsed_body["error"]
    end
  end

  test "a sound that went to the store is out of reach, and says so, while the store's settings are not all there" do
    sample = with_an_object_store { add("Far") }
    # As the row stands on a server whose store is R2, started again with only some of its settings, or none.
    sample.audio_file.blob.update_column :service_name, "r2"

    get audio_library_sound_path(sample)

    assert_response :service_unavailable
    assert_equal ObjectStore::UNREACHABLE, response.parsed_body["error"]
  end

  test "a sound deleted from the library is removed from the store" do
    sample = with_an_object_store { add("Far") }
    service, key = sample.audio_file.service, sample.audio_file.key

    perform_enqueued_jobs { delete library_sound_path(sample) }

    assert_not service.exist?(key)
  end

  private
    def wav
      fixture_file_upload("tone.wav", "audio/wav")
    end

    def add(name)
      post library_sounds_path, params: { name: name, audio: wav }
      assert_response :created

      # By its id alone, not through Current: what a test keeps there is gone when a request clears it.
      Sample.find(response.parsed_body.dig("sample", "id"))
    end

    def with_forgery_protection
      held = ActionController::Base.allow_forgery_protection
      ActionController::Base.allow_forgery_protection = true
      yield
    ensure
      ActionController::Base.allow_forgery_protection = held
    end

    # As with the disk full: the row is written, and the bytes that follow it are not.
    def while_the_disk_takes_nothing
      disk = ActiveStorage::Blob.service
      disk.define_singleton_method(:upload) { |*, **| raise Errno::ENOSPC }
      yield
    ensure
      disk.singleton_class.send(:remove_method, :upload)
    end
end
