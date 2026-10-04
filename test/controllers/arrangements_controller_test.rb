require "test_helper"

class ArrangementsControllerTest < ActionDispatch::IntegrationTest
  SCORE = { "id" => "ambient-live", "tracks" => [ { "id" => "synth", "kind" => "instrument" } ], "groups" => [ { "id" => "clips" } ] }.freeze

  setup do
    @user = users(:owner)
    sign_in_as @user
  end

  test "index lists the account's saved sessions, latest first, without their scores" do
    older = save_arrangement("Older")
    newer = save_arrangement("Newer")
    older.update_columns(updated_at: 1.hour.ago)
    save_arrangement("Not yours", user: users(:other))

    get arrangements_path

    assert_response :success
    listed = response.parsed_body["arrangements"]
    assert_equal %w[ Newer Older ], listed.pluck("name")
    assert_equal [ newer.id, older.id ], listed.pluck("id")
    assert_equal %w[ id name revision updated_at ], listed.first.keys.sort
  end

  test "show hands back the score and the made sounds as they were saved" do
    # A list with a null in it is what params would have spoiled.
    score = SCORE.merge("lanes" => [ { "breakpoints" => [ nil, 1.5 ] } ])
    arrangement = save_arrangement("Dusk", score: score, made: [ { "sampleId" => 2_000_000_000 } ])

    get arrangement_path(arrangement)

    assert_response :success
    assert_equal "Dusk", response.parsed_body["name"]
    assert_equal score, response.parsed_body["score"]
    assert_equal [ { "sampleId" => 2_000_000_000 } ], response.parsed_body["made"]
  end

  test "create saves a session under a name" do
    score = SCORE.merge("lanes" => [ { "breakpoints" => [ nil, 1.5 ] } ])

    assert_difference -> { @user.arrangements.count }, +1 do
      post arrangements_path, params: { name: " Dusk ", score: score, made: [] }, as: :json
    end

    assert_response :created
    saved = @user.arrangements.sole
    assert_equal({ "id" => saved.id, "name" => "Dusk", "updated_at" => saved.updated_at.iso8601, "revision" => 0 }, response.parsed_body)
    assert_equal score, saved.score
  end

  test "create says why a session was not saved" do
    save_arrangement("Dusk")

    assert_no_difference -> { Arrangement.count } do
      post arrangements_path, params: { name: "Dusk", score: SCORE }, as: :json
    end

    assert_response :unprocessable_entity
    assert_equal "Name is already the name of a saved session", response.parsed_body["error"]

    post arrangements_path, params: { name: "Other", score: "not a score" }, as: :json
    assert_response :unprocessable_entity
  end

  test "of two saves under one name at once, the second is told the name is taken, not answered with an error page" do
    taken = save_arrangement("Dusk")
    other = save_arrangement("Dawn")

    with_the_name_not_seen_to_be_taken do
      assert_no_difference -> { Arrangement.count } do
        post arrangements_path, params: { name: "Dusk", score: SCORE }, as: :json
      end
      assert_response :unprocessable_entity
      assert_equal "Name is already the name of a saved session", response.parsed_body["error"]

      patch arrangement_path(other), params: { name: "Dusk", score: SCORE }, as: :json
      assert_response :unprocessable_entity
      assert_equal "Name is already the name of a saved session", response.parsed_body["error"]
    end

    assert_equal "Dawn", other.reload.name
    assert_equal "Dusk", taken.reload.name
  end

  test "create refuses a body that is not JSON" do
    post arrangements_path, params: "not json", headers: { "Content-Type" => "application/json" }

    assert_response :unprocessable_entity
  end

  test "update saves over a session, and renames it" do
    arrangement = save_arrangement("Dusk")
    arrangement.update_columns(updated_at: 1.hour.ago)
    next_score = SCORE.merge("meta" => { "key" => { "root" => 2 } })

    patch arrangement_path(arrangement), params: { name: "Dawn", score: next_score, made: [] }, as: :json

    assert_response :success
    assert_equal "Dawn", arrangement.reload.name
    assert_equal next_score, arrangement.score
    assert_operator arrangement.updated_at, :>, 1.minute.ago
  end

  test "update counts the saves, and a save that names the one it started from goes in over that one only" do
    arrangement = save_arrangement("Dusk")
    mine = SCORE.merge("meta" => { "key" => { "root" => 2 } })
    theirs = SCORE.merge("meta" => { "key" => { "root" => 7 } })

    patch arrangement_path(arrangement), params: { name: "Dusk", score: mine, made: [], revision: 0 }, as: :json
    assert_response :success
    assert_equal 1, response.parsed_body["revision"]

    # Another device, still on the session as it first was.
    patch arrangement_path(arrangement), params: { name: "Dusk", score: theirs, made: [], revision: 0 }, as: :json
    assert_response :conflict
    assert_equal "This session was saved from somewhere else since it was opened here.", response.parsed_body["error"]
    assert_equal arrangement.reload.summary.as_json, response.parsed_body["current"]
    assert_equal 1, response.parsed_body["current"]["revision"]
    assert_equal mine, arrangement.score

    # It looks at what is there, and saves over it knowingly.
    patch arrangement_path(arrangement), params: { name: "Dusk", score: theirs, made: [], revision: 1 }, as: :json
    assert_response :success
    assert_equal 2, response.parsed_body["revision"]
    assert_equal theirs, arrangement.reload.score
  end

  test "update that names a revision no save could have is answered as one saved over, not with an error page" do
    arrangement = save_arrangement("Dusk")

    [ 2**63, 2**70 ].each do |revision|
      patch arrangement_path(arrangement), params: { name: "Dusk", score: SCORE.merge("bpm" => 90), made: [], revision: revision }, as: :json

      assert_response :conflict
      assert_equal 0, response.parsed_body["current"]["revision"]
    end

    assert_equal SCORE, arrangement.reload.score
  end

  test "update that names no revision goes in whatever was saved since" do
    arrangement = save_arrangement("Dusk")
    arrangement.update!(score: SCORE.merge("meta" => { "seed" => 3 }))
    next_score = SCORE.merge("meta" => { "seed" => 9 })

    patch arrangement_path(arrangement), params: { name: "Dusk", score: next_score, made: [] }, as: :json
    assert_response :success
    assert_equal 2, response.parsed_body["revision"]

    # Anything that is not a count is no revision.
    patch arrangement_path(arrangement), params: { name: "Dusk", score: SCORE, made: [], revision: "0" }, as: :json
    assert_response :success
    assert_equal SCORE, arrangement.reload.score
  end

  test "update with nothing changed leaves the revision where it was" do
    arrangement = save_arrangement("Dusk")

    patch arrangement_path(arrangement), params: { name: "Dusk", score: SCORE, made: [], revision: 0 }, as: :json

    assert_response :success
    assert_equal 0, response.parsed_body["revision"]
  end

  test "destroy deletes a saved session" do
    arrangement = save_arrangement("Dusk")

    assert_difference -> { Arrangement.count }, -1 do
      delete arrangement_path(arrangement), as: :json
    end

    assert_response :no_content
  end

  test "another account's sessions are out of reach" do
    theirs = save_arrangement("Theirs", user: users(:other))

    get arrangement_path(theirs)
    assert_response :not_found
    assert_equal "That saved session is gone.", response.parsed_body["error"]

    patch arrangement_path(theirs), params: { name: "Mine", score: SCORE }, as: :json
    assert_response :not_found

    delete arrangement_path(theirs), as: :json
    assert_response :not_found
    assert_equal "Theirs", theirs.reload.name
  end

  test "everything needs a sign-in, and says so instead of redirecting" do
    sign_out

    get arrangements_path
    assert_response :unauthorized
    assert_equal "Sign in to save sessions and open them again.", response.parsed_body["error"]

    assert_no_difference -> { Arrangement.count } do
      post arrangements_path, params: { name: "Dusk", score: SCORE }, as: :json
    end
    assert_response :unauthorized
  end

  test "a session names the takes it uses once their audio is in the account" do
    uid = "0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11"
    takes = [ { "sampleId" => 3_000_000_001, "uid" => uid, "name" => "Take 1", "durationSec" => 1.0, "createdAt" => nil } ]

    assert_no_difference -> { Arrangement.count } do
      post arrangements_path, params: { name: "Dusk", score: SCORE, takes: takes }, as: :json
    end
    assert_response :unprocessable_entity
    assert_equal "The audio of 1 recorded take was not uploaded", response.parsed_body["error"]

    post takes_path, params: { uid: uid, audio: fixture_file_upload("tone.wav", "audio/wav") }
    post arrangements_path, params: { name: "Dusk", score: SCORE, takes: takes }, as: :json
    assert_response :created

    get arrangement_path(response.parsed_body["id"])
    assert_equal takes, response.parsed_body["takes"]
  end

  test "a session saved before takes were kept has none" do
    get arrangement_path(save_arrangement("Dusk"))

    assert_equal [], response.parsed_body["takes"]
    assert_equal [], response.parsed_body["files"]
  end

  test "a session names the audio files it uses once they are in the account" do
    uid = "9f86d081884c7d659a2feaa0c55ad015"
    files = [ { "sampleId" => -1, "uid" => uid, "name" => "Rain.mp3", "file" => "audio/files/#{uid}.mp3", "type" => "audio/mpeg" } ]

    assert_no_difference -> { Arrangement.count } do
      post arrangements_path, params: { name: "Dusk", score: SCORE, files: files }, as: :json
    end
    assert_response :unprocessable_entity
    assert_equal "1 audio file was not uploaded", response.parsed_body["error"]

    post sound_files_path, params: { uid: uid, audio: fixture_file_upload("tone.wav", "audio/wav") }
    post arrangements_path, params: { name: "Dusk", score: SCORE, files: files }, as: :json
    assert_response :created

    get arrangement_path(response.parsed_body["id"])
    assert_equal files, response.parsed_body["files"]
  end

  test "a save that says nothing of audio files leaves none behind" do
    uid = "9f86d081884c7d659a2feaa0c55ad015"
    post sound_files_path, params: { uid: uid, audio: fixture_file_upload("tone.wav", "audio/wav") }
    arrangement = save_arrangement("Dusk")
    arrangement.update!(files: [ { "sampleId" => -1, "uid" => uid, "name" => "Rain.mp3" } ])

    # From an app that does not know of them: its sound -1 may be another sound altogether.
    patch arrangement_path(arrangement), params: { name: "Dusk", score: SCORE.merge("bpm" => 90), made: [] }, as: :json
    assert_response :success
    assert_equal [], arrangement.reload.files
  end

  test "update with no score in it is refused, and the session keeps its audio files" do
    uid = "9f86d081884c7d659a2feaa0c55ad015"
    post sound_files_path, params: { uid: uid, audio: fixture_file_upload("tone.wav", "audio/wav") }
    arrangement = save_arrangement("Dusk")
    files = [ { "sampleId" => -1, "uid" => uid, "name" => "Rain.mp3" } ]
    arrangement.update!(files: files)
    SoundFile.update_all(created_at: 2.hours.ago)

    [ "{}", "[]", { name: "Dusk", made: [] }.to_json ].each do |body|
      patch arrangement_path(arrangement), params: body, headers: { "Content-Type" => "application/json" }

      assert_response :unprocessable_entity, "expected #{body} to be refused"
      assert_equal "Score must be an arrangement", response.parsed_body["error"]
    end

    assert_equal files, arrangement.reload.files
    assert_equal 1, arrangement.lock_version, "nothing was saved, so the revision stays"
    assert @user.sound_files.exists?(uid: uid), "the audio went with a save that saved nothing"
  end

  test "a session too large for the account is refused in words" do
    stub_const(ArrangementsController, :MAX_BODY_SIZE, 64) do
      post arrangements_path, params: { name: "Dusk", score: SCORE.merge("pad" => "x" * 100) }, as: :json
    end

    assert_response :content_too_large
    assert_match "too large", response.parsed_body["error"]
  end

  private
    def save_arrangement(name, user: @user, score: SCORE, made: [])
      user.arrangements.create!(name: name, score: score, made: made)
    end

    # As when another save took the name after this one looked for it and before it was written:
    # the look finds nothing, and the index on the table is what refuses the second.
    def with_the_name_not_seen_to_be_taken
      look = Arrangement.validators_on(:name).grep(ActiveRecord::Validations::UniquenessValidator).sole
      look.define_singleton_method(:validate_each) { |*| }
      yield
    ensure
      look.singleton_class.send(:remove_method, :validate_each)
    end
end
