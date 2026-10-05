require "test_helper"
require "test_helpers/piece_test_helper"

class ArrangementsControllerTest < ActionDispatch::IntegrationTest
  include PieceTestHelper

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
    assert_equal %w[ id latest name revision saved_by shared_with updated_at ], listed.first.keys.sort
  end

  test "index lists the account's own pieces and those shared with it each under its own key, and says which account answers" do
    mine = save_arrangement("Mine")
    theirs = save_arrangement("Theirs", user: users(:other))
    PieceShare.share(theirs, @user.email_address)
    PieceShare.share(mine, "nobody@example.com")
    save_arrangement("Not shared", user: users(:other))

    get arrangements_path

    assert_response :success
    assert_equal %w[ account arrangements shared ], response.parsed_body.keys.sort
    assert_equal @user.public_id, response.parsed_body["account"]
    assert_equal [ { "id" => mine.id, "name" => "Mine", "updated_at" => mine.updated_at.iso8601, "revision" => 0, "latest" => 0,
      "shared_with" => 1, "saved_by" => nil } ], response.parsed_body["arrangements"]
    assert_equal [ { "id" => theirs.id, "name" => "Theirs", "updated_at" => theirs.updated_at.iso8601, "revision" => 0,
      "by" => "Robin", "saved_by" => nil, "opened" => false } ], response.parsed_body["shared"]
  end

  test "index says who saved a piece last: you after a save of your own from another browser, a member by name after theirs" do
    post arrangements_path, params: { name: "Dusk", score: SCORE, made: [] }, as: :json
    piece = @user.arrangements.sole
    PieceShare.share(piece, "other@example.com")

    get arrangements_path
    assert_equal({ "name" => "Sam", "you" => true }, response.parsed_body["arrangements"].sole["saved_by"])

    sign_in_as users(:other)
    get arrangements_path
    assert_equal({ "name" => "Sam", "you" => false }, response.parsed_body["shared"].sole["saved_by"])

    patch arrangement_path(piece), params: { score: SCORE.merge("bpm" => 90), made: [], revision: 0 }, as: :json
    assert_response :success
    get arrangements_path
    assert_equal({ "name" => "Robin", "you" => true }, response.parsed_body["shared"].sole["saved_by"])

    sign_in_as @user
    get arrangements_path
    assert_equal({ "name" => "Robin", "you" => false }, response.parsed_body["arrangements"].sole["saved_by"])
  end

  test "index leaves the saver out after a save that did not say who made it, as an earlier build's" do
    post arrangements_path, params: { name: "Dusk", score: SCORE, made: [] }, as: :json
    @user.arrangements.sole.update!(score: SCORE.merge("bpm" => 90))

    get arrangements_path

    assert_equal 1, response.parsed_body["arrangements"].sole["latest"]
    assert_nil response.parsed_body["arrangements"].sole["saved_by"]
  end

  test "index says of a last save whose account has since gone that it was someone else's, with no name" do
    post arrangements_path, params: { name: "Dusk", score: SCORE, made: [] }, as: :json
    piece = @user.arrangements.sole
    PieceShare.share(piece, "other@example.com")
    sign_in_as users(:other)
    patch arrangement_path(piece), params: { score: SCORE.merge("bpm" => 90), made: [], revision: 0 }, as: :json
    assert_response :success

    users(:other).destroy!

    sign_in_as @user
    get arrangements_path
    assert_equal [ 0, 1, { "name" => nil, "you" => false } ], response.parsed_body["arrangements"].sole.values_at("revision", "latest", "saved_by")

    # A save that started from the owner's last is told the same of the one that went in since.
    patch arrangement_path(piece), params: { name: "Dusk", score: SCORE.merge("bpm" => 100), made: [], revision: 0 }, as: :json
    assert_response :conflict
    assert_equal({ "name" => nil, "you" => false }, response.parsed_body["current"]["saved_by"])
  end

  test "an own piece is listed at its owner's last save, with the piece's latest beside it, until the owner saves again" do
    # Saved before the server kept whose save is whose: its one revision is both.
    piece = save_arrangement("Dusk")
    piece.update!(score: SCORE.merge("bpm" => 80))
    PieceShare.share(piece, "other@example.com")

    get arrangements_path
    assert_equal [ 1, 1 ], response.parsed_body["arrangements"].sole.values_at("revision", "latest")

    sign_in_as users(:other)
    patch arrangement_path(piece), params: { score: SCORE.merge("bpm" => 90), made: [], revision: 1 }, as: :json
    assert_response :success
    assert_equal 2, response.parsed_body["revision"]
    get arrangements_path
    assert_equal 2, response.parsed_body["shared"].sole["revision"]
    patch arrangement_path(piece), params: { score: SCORE.merge("bpm" => 100), made: [], revision: 2 }, as: :json
    assert_response :success

    sign_in_as @user
    get arrangements_path
    assert_equal [ 1, 3 ], response.parsed_body["arrangements"].sole.values_at("revision", "latest")
    get arrangement_path(piece)
    assert_equal 3, response.parsed_body["revision"]

    # What a build from before this sends: the revision its list gave it. It is refused, and settles with the true one.
    patch arrangement_path(piece), params: { name: "Dusk", score: SCORE, made: [], revision: 1 }, as: :json
    assert_response :conflict
    assert_equal 3, response.parsed_body["current"]["revision"]

    patch arrangement_path(piece), params: { name: "Dusk", score: SCORE, made: [], revision: 3 }, as: :json
    assert_response :success
    get arrangements_path
    assert_equal [ 4, 4 ], response.parsed_body["arrangements"].sole.values_at("revision", "latest")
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
    assert_equal arrangement.reload.summary.as_json.merge("saved_by" => { "name" => "Sam", "you" => true }), response.parsed_body["current"]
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

  test "another account's pieces that are not shared with this one are out of reach, and so is one that is not there" do
    theirs = save_arrangement("Theirs", user: users(:other))
    PieceShare.share(theirs, "nobody@example.com")
    gone = { "error" => "That saved session is gone.", "account" => @user.public_id }

    get arrangement_path(theirs)
    assert_response :not_found
    assert_equal gone, response.parsed_body

    patch arrangement_path(theirs), params: { name: "Mine", score: SCORE, revision: 0 }, as: :json
    assert_response :not_found
    assert_equal gone, response.parsed_body

    delete arrangement_path(theirs), as: :json
    assert_response :not_found
    assert_equal gone, response.parsed_body
    assert_equal "Theirs", theirs.reload.name

    mine = save_arrangement("Mine")
    delete arrangement_path(mine), as: :json
    get arrangement_path(mine)
    assert_response :not_found
    assert_equal gone, response.parsed_body
  end

  test "a person a piece is shared with opens it, and saves it under the name its owner gave it" do
    theirs = save_arrangement("Theirs", user: users(:other))
    PieceShare.share(theirs, @user.email_address)
    next_score = SCORE.merge("meta" => { "key" => { "root" => 2 } })

    get arrangement_path(theirs)
    assert_response :success
    assert_equal [ "Theirs", SCORE, 0 ], response.parsed_body.values_at("name", "score", "revision")

    patch arrangement_path(theirs), params: { name: "Mine now", score: next_score, made: [], revision: 0 }, as: :json

    assert_response :success
    assert_equal({ "id" => theirs.id, "name" => "Theirs", "updated_at" => theirs.reload.updated_at.iso8601, "revision" => 1 }, response.parsed_body)
    assert_equal "Theirs", theirs.name
    assert_equal next_score, theirs.score
    assert_equal users(:other), theirs.user
  end

  test "a save by a person a piece is shared with that names no revision is refused, and the owner's goes in as it always did" do
    theirs = save_arrangement("Theirs", user: users(:other))
    PieceShare.share(theirs, @user.email_address)

    [ { score: SCORE.merge("bpm" => 90), made: [] }, { score: SCORE.merge("bpm" => 90), made: [], revision: "0" } ].each do |save|
      patch arrangement_path(theirs), params: save, as: :json

      assert_response :unprocessable_entity
      assert_equal({ "error" => "A save of a piece that is shared with you says which save it started from." }, response.parsed_body)
    end
    assert_equal SCORE, theirs.reload.score
    assert_equal 0, theirs.lock_version

    sign_in_as users(:other)
    patch arrangement_path(theirs), params: { name: "Theirs", score: SCORE.merge("bpm" => 90), made: [] }, as: :json
    assert_response :success
    assert_equal 1, response.parsed_body["revision"]
  end

  test "a save over one that was made since is answered with who made that one: the owner by name, or you" do
    theirs = save_arrangement("Theirs", user: users(:other))
    PieceShare.share(theirs, @user.email_address)
    sign_in_as users(:other)
    patch arrangement_path(theirs), params: { name: "Theirs", score: SCORE.merge("bpm" => 90), made: [], revision: 0 }, as: :json
    assert_response :success

    # The owner's other browser, still on the piece as it first was.
    patch arrangement_path(theirs), params: { name: "Theirs", score: SCORE.merge("bpm" => 100), made: [], revision: 0 }, as: :json
    assert_response :conflict
    assert_equal({ "name" => "Robin", "you" => true }, response.parsed_body["current"]["saved_by"])

    sign_in_as @user
    patch arrangement_path(theirs), params: { score: SCORE.merge("bpm" => 110), made: [], revision: 0 }, as: :json
    assert_response :conflict
    assert_equal "This session was saved from somewhere else since it was opened here.", response.parsed_body["error"]
    assert_equal({ "id" => theirs.id, "name" => "Theirs", "updated_at" => theirs.reload.updated_at.iso8601, "revision" => 1,
      "saved_by" => { "name" => "Robin", "you" => false } }, response.parsed_body["current"])
    assert_equal SCORE.merge("bpm" => 90), theirs.score
  end

  test "a person a piece is shared with cannot delete it, and is told so in a sentence that is not a share's end" do
    theirs = save_arrangement("Theirs", user: users(:other))
    PieceShare.share(theirs, @user.email_address)

    assert_no_difference -> { Arrangement.count } do
      delete arrangement_path(theirs), as: :json
    end

    assert_response :forbidden
    assert_equal({ "error" => "Only the person whose piece this is can do that." }, response.parsed_body)
  end

  test "once a share has ended, and once the piece is gone, the person it was shared with is told the share ended, and anyone else that there is no such piece" do
    theirs = save_arrangement("Theirs", user: users(:other))
    share = PieceShare.share(theirs, @user.email_address)
    share.open_by(@user)
    third = User.create!(email_address: "third@example.com", name: "Third", password: "a long password")
    ended = { "error" => "This piece is no longer shared with you.", "share" => "ended" }
    save = { score: SCORE.merge("bpm" => 90), made: [], revision: 0 }

    [ -> { share.end! }, -> { theirs.destroy! } ].each do |ending|
      ending.call

      sign_in_as @user
      get arrangement_path(theirs)
      assert_response :forbidden
      assert_equal ended, response.parsed_body
      patch arrangement_path(theirs), params: save, as: :json
      assert_response :forbidden
      assert_equal ended, response.parsed_body
      delete arrangement_path(theirs), as: :json
      assert_response :forbidden
      assert_equal ended, response.parsed_body

      sign_in_as third
      gone = { "error" => "That saved session is gone.", "account" => third.public_id }
      get arrangement_path(theirs)
      assert_response :not_found
      assert_equal gone, response.parsed_body
      patch arrangement_path(theirs), params: save, as: :json
      assert_response :not_found
      delete arrangement_path(theirs), as: :json
      assert_response :not_found
    end

    assert_not Arrangement.exists?(theirs.id)
  end

  test "a share that was opened, ended, made again and ended again is still answered as one that ended, and so is one whose piece went instead" do
    ended = { "error" => "This piece is no longer shared with you.", "share" => "ended" }

    { "Ended" => ->(piece) { piece.share_of(@user).end! }, "Gone" => ->(piece) { piece.reload.destroy! } }.each do |name, ending|
      theirs = save_arrangement(name, user: users(:other))
      share = PieceShare.share(theirs, @user.email_address)
      share.open_by(@user)
      share.end!
      PieceShare.share(theirs, @user.email_address)

      # The person's page holds the piece from the first time, and saves it without opening it again.
      patch arrangement_path(theirs), params: { score: SCORE.merge("bpm" => 90), made: [], revision: 0 }, as: :json
      assert_response :success

      ending.call(theirs)

      patch arrangement_path(theirs), params: { score: SCORE.merge("bpm" => 100), made: [], revision: 1 }, as: :json
      assert_response :forbidden, name
      assert_equal ended, response.parsed_body
      get arrangement_path(theirs)
      assert_response :forbidden, name
      assert_equal ended, response.parsed_body
    end
  end

  test "a share that ended before any account opened it leaves nothing behind, and the account with its address is told there is no such piece" do
    theirs = save_arrangement("Theirs", user: users(:other))
    PieceShare.share(theirs, @user.email_address).end!
    gone = { "error" => "That saved session is gone.", "account" => @user.public_id }

    assert_equal 0, PieceShare.count
    get arrangement_path(theirs)
    assert_response :not_found
    assert_equal gone, response.parsed_body
    patch arrangement_path(theirs), params: { score: SCORE.merge("bpm" => 90), made: [], revision: 0 }, as: :json
    assert_response :not_found
    assert_equal gone, response.parsed_body
  end

  test "a piece that was later given a deleted piece's id is not reached through the deleted piece's share" do
    theirs = save_arrangement("Theirs", user: users(:other))
    PieceShare.share(theirs, @user.email_address)
    # Gone without its callbacks, as an earlier build deletes it: the share is left as it was.
    theirs.delete
    later = travel(1.minute) { users(:other).arrangements.create!(id: theirs.id, name: "Later", score: SCORE) }

    get arrangement_path(later)
    assert_response :forbidden
    assert_equal "ended", response.parsed_body["share"]

    patch arrangement_path(later), params: { score: SCORE.merge("bpm" => 90), made: [], revision: 0 }, as: :json
    assert_response :forbidden
    assert_equal SCORE, later.reload.score

    get arrangements_path
    assert_equal [], response.parsed_body["shared"]
  end

  test "a share whose owner is not the piece's owner gives no access" do
    theirs = save_arrangement("Theirs", user: users(:other))
    third = User.create!(email_address: "third@example.com", name: "Third", password: "a long password")
    PieceShare.share(theirs, @user.email_address).update_columns(owner_id: third.id)

    get arrangement_path(theirs)
    assert_response :forbidden
    assert_equal "ended", response.parsed_body["share"]

    get arrangements_path
    assert_equal [], response.parsed_body["shared"]
  end

  test "an account with no name is told where to give one before it opens or saves a piece shared with it" do
    nameless = User.owner
    theirs = save_arrangement("Theirs", user: users(:other))
    PieceShare.share(theirs, nameless.email_address)
    sign_in_as nameless
    told = { "error" => "Sharing shows other people your name, and your account has none yet. Give it one under Your name in Settings." }

    get arrangement_path(theirs)
    assert_response :unprocessable_entity
    assert_equal told, response.parsed_body

    patch arrangement_path(theirs), params: { score: SCORE.merge("bpm" => 90), made: [], revision: 0 }, as: :json
    assert_response :unprocessable_entity
    assert_equal told, response.parsed_body
    assert_equal SCORE, theirs.reload.score

    # Its own pieces need no name.
    post arrangements_path, params: { name: "Mine", score: SCORE, made: [] }, as: :json
    assert_response :created
    get arrangement_path(response.parsed_body["id"])
    assert_response :success
  end

  test "destroy deletes a piece that someone else saved after the delete had read it" do
    arrangement = save_arrangement("Dusk")
    PieceShare.share(arrangement, "other@example.com").open_by(users(:other))

    with_a_save_landing_before_the_delete(arrangement, by: users(:other)) do
      assert_difference -> { Arrangement.count }, -1 do
        delete arrangement_path(arrangement), as: :json
      end
    end

    assert_response :no_content
    assert PieceShare.sole.ended_at
  end

  test "a piece that is deleted while a save of it is under way is answered as one that had gone before: to its owner as gone, with the account" do
    mine = save_arrangement("Mine")

    with_the_piece_deleted_once_found(mine, asked_by: @user) do
      patch arrangement_path(mine), params: { name: "Mine", score: SCORE.merge("bpm" => 90), made: [], revision: 0 }, as: :json
    end

    assert_response :not_found
    assert_equal({ "error" => PieceAccess::GONE, "account" => @user.public_id }, response.parsed_body)
    assert_not Arrangement.exists?(mine.id)
  end

  test "a piece that is deleted while a save of it is under way is answered as one that had gone before: to a person it is shared with as a share that ended" do
    theirs = save_arrangement("Theirs", user: users(:other))
    PieceShare.share(theirs, @user.email_address).open_by(@user)

    with_the_piece_deleted_once_found(theirs, asked_by: @user) do
      patch arrangement_path(theirs), params: { score: SCORE.merge("bpm" => 90), made: [], revision: 0 }, as: :json
    end

    assert_response :forbidden
    assert_equal({ "error" => "This piece is no longer shared with you.", "share" => "ended" }, response.parsed_body)
    assert_not Arrangement.exists?(theirs.id)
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

    # As when a save by someone else goes in after the delete read the piece and before it wrote:
    # the first delete of the piece finds it saved since.
    def with_a_save_landing_before_the_delete(arrangement, by:)
      landed = false
      land = lambda do |_deleted|
        next if landed

        landed = true
        saved = Arrangement.find(arrangement.id)
        saved.assign_attributes(score: SCORE.merge("bpm" => 90))
        saved.save_by(by)
      end
      Arrangement.set_callback :destroy, :before, land
      yield
    ensure
      Arrangement.skip_callback :destroy, :before, land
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
