require "test_helper"
require "test_helpers/piece_test_helper"

class Pieces::CopiesControllerTest < ActionDispatch::IntegrationTest
  include PieceTestHelper

  SCORE = { "id" => "ambient-live", "tracks" => [ { "id" => "synth", "kind" => "instrument" } ], "groups" => [ { "id" => "clips" } ] }.freeze
  MADE = [ { "sampleId" => 2_000_000_000, "notes" => [ { "note" => 60, "gain" => nil } ] } ].freeze
  TAKE_UID = "0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11".freeze
  OTHER_TAKE_UID = "7c1d2a90-33aa-4b1e-8d6f-5a4e1b2c3d4e".freeze
  FILE_UID = "9f86d081884c7d659a2feaa0c55ad015".freeze
  TAKES = [ { "sampleId" => 3_000_000_001, "uid" => TAKE_UID, "name" => "Take 1", "durationSec" => 1.0 } ].freeze
  FILES = [ { "sampleId" => -1, "uid" => FILE_UID, "name" => "Rain.mp3", "file" => "audio/files/#{FILE_UID}.mp3", "type" => "audio/mpeg" } ].freeze
  ENDED = { "error" => "This piece is no longer shared with you.", "share" => "ended" }.freeze

  setup do
    @owner = users(:owner)
    @friend = users(:other)
    keep_take TAKE_UID
    @owner.sound_files.new(uid: FILE_UID).tap { |file| file.audio.attach(io: file_fixture("not_audio.txt").open, filename: FILE_UID) }.save!
    @piece = @owner.arrangements.create!(name: "Dusk", score: SCORE, made: MADE, takes: TAKES, files: FILES)
    @share = PieceShare.share(@piece, @friend.email_address)
    @share.open_by(@friend)
    sign_in_as @friend
  end

  test "a person the piece is shared with takes a copy: a piece of their own with the same score, lists and audio, for which no audio is stored again" do
    assert_no_difference -> { ActiveStorage::Blob.count } do
      assert_no_enqueued_jobs do
        post arrangement_copy_path(@piece)
      end
    end

    assert_response :created
    copy = @friend.arrangements.sole
    assert_equal({ "id" => copy.id, "name" => "Dusk", "updated_at" => copy.updated_at.iso8601, "revision" => 0, "left_out" => [] }, response.parsed_body)

    get arrangement_path(copy)
    assert_response :success
    assert_equal [ "Dusk", SCORE, MADE, TAKES, FILES ], response.parsed_body.values_at("name", "score", "made", "takes", "files")

    # A piece as any they saved themselves: theirs alone, and its last save their own.
    get arrangements_path
    assert_equal [ copy.id ], response.parsed_body["arrangements"].pluck("id")
    assert_equal [ 0, { "name" => "Robin", "you" => true } ], response.parsed_body["arrangements"].sole.values_at("shared_with", "saved_by")

    get take_path(TAKE_UID)
    assert_response :success
    assert_equal file_fixture("tone.wav").binread, response.body
    get sound_file_path(FILE_UID)
    assert_response :success
    assert_equal file_fixture("not_audio.txt").binread, response.body
  end

  test "the copy keeps its audio after the owner's piece is deleted and the owner's audio has gone with it" do
    post arrangement_copy_path(@piece)
    Take.update_all(created_at: 2.hours.ago)
    SoundFile.update_all(created_at: 2.hours.ago)

    sign_in_as @owner
    # Each file is asked to go as the owner's row does, by a job that runs after.
    assert_performed_jobs 2, only: ActiveStorage::PurgeJob do
      delete arrangement_path(@piece)
    end
    assert_response :no_content
    assert_equal [ 0, 0 ], [ @owner.takes.count, @owner.sound_files.count ]

    sign_in_as @friend
    get take_path(TAKE_UID)
    assert_response :success
    assert_equal file_fixture("tone.wav").binread, response.body
    get sound_file_path(FILE_UID)
    assert_response :success
    assert_equal file_fixture("not_audio.txt").binread, response.body
  end

  test "the owner takes a copy of their own piece, under the name counted on, with the audio they have" do
    sign_in_as @owner

    assert_no_difference [ -> { Take.count }, -> { SoundFile.count }, -> { ActiveStorage::Attachment.count } ] do
      post arrangement_copy_path(@piece)
    end

    assert_response :created
    assert_equal [ "Dusk 2", 0, [] ], response.parsed_body.values_at("name", "revision", "left_out")
    assert_equal [ TAKES, FILES ], Arrangement.find(response.parsed_body["id"]).then { |copy| [ copy.takes, copy.files ] }

    post arrangement_copy_path(@piece)
    assert_response :created
    assert_equal "Dusk 3", response.parsed_body["name"]
  end

  test "a copy of a piece that names a take the owner's account no longer has is made without it, and the answer names the take" do
    keep_take OTHER_TAKE_UID
    @piece.update!(takes: TAKES + [ { "sampleId" => 3_000_000_002, "uid" => OTHER_TAKE_UID, "name" => "Tape hiss", "durationSec" => 2.0 } ])
    @owner.takes.find_by!(uid: OTHER_TAKE_UID).destroy!

    post arrangement_copy_path(@piece)

    assert_response :created
    assert_equal [ "Tape hiss" ], response.parsed_body["left_out"]
    copy = @friend.arrangements.sole
    assert_equal [ TAKES, FILES, SCORE ], [ copy.takes, copy.files, copy.score ]
    assert_equal [ TAKE_UID ], @friend.takes.pluck(:uid)
  end

  test "a person with no name is told to give one before they copy a piece that is shared with them, and copies their own without one" do
    nameless = User.owner
    PieceShare.share(@piece, nameless.email_address)
    theirs = nameless.arrangements.create!(name: "Dawn", score: SCORE)
    sign_in_as nameless

    assert_no_difference -> { Arrangement.count } do
      post arrangement_copy_path(@piece)
    end
    assert_response :unprocessable_entity
    assert_equal({ "error" => "Sharing shows other people your name, and your account has none yet. Give it one under Your name in Settings." }, response.parsed_body)

    post arrangement_copy_path(theirs)
    assert_response :created
    assert_equal "Dawn 2", response.parsed_body["name"]
  end

  test "once the share has ended, a copy is refused as an ended share" do
    @share.end!

    assert_no_difference [ -> { Arrangement.count }, -> { Take.count } ] do
      post arrangement_copy_path(@piece)
    end

    assert_response :forbidden
    assert_equal ENDED, response.parsed_body
  end

  test "a copy of a piece that is deleted while the request is under way is refused as an ended share, and nothing is made" do
    with_the_piece_deleted_once_found(@piece, asked_by: @friend) do
      post arrangement_copy_path(@piece)
    end

    assert_response :forbidden
    assert_equal ENDED, response.parsed_body
    assert_equal [ 0, 0, 0, 0 ], [ Arrangement.count, @friend.takes.count, @friend.sound_files.count, @friend.arrangements.count ]
  end

  test "someone the piece was never shared with is told there is no such piece, and nobody signed in is told to sign in" do
    stranger = User.create!(email_address: "third@example.com", name: "Kit", password: "a long password")

    sign_in_as stranger
    assert_no_difference [ -> { Arrangement.count }, -> { Take.count } ] do
      post arrangement_copy_path(@piece)
    end
    assert_response :not_found
    assert_equal({ "error" => "That saved session is gone.", "account" => stranger.public_id }, response.parsed_body)

    sign_out
    post arrangement_copy_path(@piece)
    assert_response :unauthorized
    assert_equal "Sign in to save sessions and open them again.", response.parsed_body["error"]
  end

  private
    def keep_take(uid)
      @owner.takes.new(uid: uid).tap do |take|
        take.audio.attach(io: file_fixture("tone.wav").open, filename: "#{uid}.wav", content_type: "audio/wav")
      end.save!
    end
end
