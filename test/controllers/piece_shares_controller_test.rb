require "test_helper"
require "test_helpers/piece_test_helper"

class PieceSharesControllerTest < ActionDispatch::IntegrationTest
  include PieceTestHelper

  SCORE = { "id" => "ambient-live", "tracks" => [ { "id" => "synth", "kind" => "instrument" } ], "groups" => [ { "id" => "clips" } ] }.freeze
  SHARED = "This piece is shared with that address. An account that has it finds the piece under Shared with you. " \
    "No mail is sent, so tell them yourself."
  OWNERS_ALONE = "Only the person whose piece this is can do that."
  ENDED = { "error" => "This piece is no longer shared with you.", "share" => "ended" }.freeze

  setup do
    @owner = users(:owner)
    @friend = users(:other)
    @piece = @owner.arrangements.create!(name: "Dusk", score: SCORE)
    sign_in_as @owner
  end

  test "sharing answers the same for an address that has an account and for one that has none, and lists both as a hint with no name" do
    post arrangement_shares_path(@piece), params: { email_address: " Other@Example.com" }, as: :json
    assert_response :created
    with_an_account = response.parsed_body

    post arrangement_shares_path(@piece), params: { email_address: "nobody@example.com" }, as: :json
    assert_response :created

    assert_equal({ "message" => SHARED }, with_an_account)
    assert_equal with_an_account, response.parsed_body

    get arrangement_shares_path(@piece)

    assert_response :success
    first, second = PieceShare.order(:id).to_a
    assert_equal({ "shares" => [
      { "id" => first.id, "hint" => "o…@example.com", "since" => first.shared_at.iso8601, "opened" => false },
      { "id" => second.id, "hint" => "n…@example.com", "since" => second.shared_at.iso8601, "opened" => false }
    ] }, response.parsed_body)
    assert_no_match "other@example.com", response.body
  end

  test "the owner is shown the person's name once they opened the piece from the page, and not after a link sent their browser to it" do
    PieceShare.share(@piece, "other@example.com")

    # What a link on another site makes a signed-in browser ask: the piece, with nothing of the page's.
    sign_in_as @friend
    get arrangement_path(@piece)
    assert_response :success

    sign_in_as @owner
    get arrangement_shares_path(@piece)
    assert_equal [ [ "o…@example.com", false, nil ] ], response.parsed_body["shares"].map { |share| share.values_at("hint", "opened", "name") }

    sign_in_as @friend
    token = page_token
    get arrangement_path(@piece), headers: { "X-CSRF-Token" => "not the page's" }
    assert_response :success
    get arrangements_path
    assert_equal false, response.parsed_body["shared"].sole["opened"]

    get arrangement_path(@piece), headers: { "X-CSRF-Token" => token }
    assert_response :success
    get arrangements_path
    assert_equal true, response.parsed_body["shared"].sole["opened"]

    sign_in_as @owner
    get arrangement_shares_path(@piece)
    assert_equal [ [ "o…@example.com", true, "Robin" ] ], response.parsed_body["shares"].map { |share| share.values_at("hint", "opened", "name") }
    assert_equal %w[ hint id name opened since ], response.parsed_body["shares"].sole.keys.sort
  end

  test "the owner's own address, a twenty-first address, what is no address and a sharer with no name are each refused in a sentence" do
    {
      "Owner@example.com" => "That is your own address. A piece is shared with someone else.",
      "nobody" => "That does not look like an email address.",
      5 => "That does not look like an email address.",
      nil => "That does not look like an email address."
    }.each do |address, why|
      post arrangement_shares_path(@piece), params: { email_address: address }, as: :json

      assert_response :unprocessable_entity, "expected #{address.inspect} to be refused"
      assert_equal({ "error" => why }, response.parsed_body)
    end
    assert_equal 0, PieceShare.count

    20.times { |n| PieceShare.share(@piece, "friend#{n}@example.com") }
    post arrangement_shares_path(@piece), params: { email_address: "other@example.com" }, as: :json
    assert_response :unprocessable_entity
    assert_equal({ "error" => "A piece is shared with 20 addresses at most. End a share to make room for another." }, response.parsed_body)

    nameless = User.owner
    theirs = nameless.arrangements.create!(name: "Dawn", score: SCORE)
    sign_in_as nameless
    assert_no_difference -> { PieceShare.count } do
      post arrangement_shares_path(theirs), params: { email_address: "other@example.com" }, as: :json
    end
    assert_response :unprocessable_entity
    assert_equal({ "error" => "Sharing shows other people your name, and your account has none yet. Give it one under Your name in Settings." }, response.parsed_body)
  end

  test "the owner ends a share, and the piece is out of the other person's list and reach" do
    share = PieceShare.share(@piece, "other@example.com")
    share.open_by(@friend)

    delete arrangement_share_path(@piece, share)
    assert_response :no_content

    get arrangement_shares_path(@piece)
    assert_equal({ "shares" => [] }, response.parsed_body)

    sign_in_as @friend
    get arrangements_path
    assert_equal [], response.parsed_body["shared"]
    get arrangement_path(@piece)
    assert_response :forbidden
    assert_equal ENDED, response.parsed_body
  end

  test "ending a share nobody opened leaves no row, and one that is not this piece's is not ended" do
    share = PieceShare.share(@piece, "nobody@example.com")
    other_piece = @owner.arrangements.create!(name: "Dawn", score: SCORE)
    elsewhere = PieceShare.share(other_piece, "other@example.com")

    delete arrangement_share_path(@piece, elsewhere)
    assert_response :not_found
    assert_equal({ "error" => "That share has ended already." }, response.parsed_body)
    assert_nil elsewhere.reload.ended_at

    delete arrangement_share_path(@piece, share)
    assert_response :no_content
    assert_equal [ elsewhere ], PieceShare.all.to_a

    delete arrangement_share_path(@piece, share)
    assert_response :not_found
  end

  test "sharing again after an end gives the piece back through the same row, as one not opened yet that stays with the person who opened it" do
    share = PieceShare.share(@piece, "other@example.com")
    share.open_by(@friend)
    delete arrangement_share_path(@piece, share)

    post arrangement_shares_path(@piece), params: { email_address: "other@example.com" }, as: :json
    assert_response :created
    assert_equal({ "message" => SHARED }, response.parsed_body)
    assert_equal @friend.id, share.reload.member_id

    get arrangement_shares_path(@piece)
    assert_equal [ [ share.id, false, nil ] ], response.parsed_body["shares"].map { |row| row.values_at("id", "opened", "name") }

    sign_in_as @friend
    token = page_token
    get arrangements_path
    assert_equal [ [ @piece.id, false ] ], response.parsed_body["shared"].map { |row| row.values_at("id", "opened") }
    get arrangement_path(@piece), headers: { "X-CSRF-Token" => token }
    assert_response :success
    get arrangements_path
    assert_equal [ [ @piece.id, true ] ], response.parsed_body["shared"].map { |row| row.values_at("id", "opened") }

    sign_in_as @owner
    get arrangement_shares_path(@piece)
    assert_equal [ [ share.id, true, "Robin" ] ], response.parsed_body["shares"].map { |row| row.values_at("id", "opened", "name") }
  end

  test "a save by a person the piece is shared with marks the share opened as opening it does, and the owner is then shown their name" do
    PieceShare.share(@piece, "other@example.com")
    sign_in_as @friend
    token = page_token

    with_forgery_protection do
      patch arrangement_path(@piece), params: { score: SCORE.merge("bpm" => 90), made: [], revision: 0 }, headers: { "X-CSRF-Token" => token }, as: :json
    end
    assert_response :success
    get arrangements_path
    assert_equal true, response.parsed_body["shared"].sole["opened"]

    sign_in_as @owner
    get arrangement_shares_path(@piece)
    assert_equal [ [ "o…@example.com", true, "Robin" ] ], response.parsed_body["shares"].map { |share| share.values_at("hint", "opened", "name") }
  end

  test "a person a piece is shared with sees none of its shares, shares it with nobody and ends nobody else's share" do
    PieceShare.share(@piece, "other@example.com").open_by(@friend)
    another = PieceShare.share(@piece, "another@example.com")
    sign_in_as @friend

    get arrangement_shares_path(@piece)
    assert_response :forbidden
    assert_equal({ "error" => OWNERS_ALONE }, response.parsed_body)

    assert_no_difference -> { PieceShare.count } do
      post arrangement_shares_path(@piece), params: { email_address: "third@example.com" }, as: :json
    end
    assert_response :forbidden
    assert_equal({ "error" => OWNERS_ALONE }, response.parsed_body)

    delete arrangement_share_path(@piece, another)
    assert_response :forbidden
    assert_equal({ "error" => OWNERS_ALONE }, response.parsed_body)
    assert PieceShare.exists?(another.id)
  end

  test "a person takes a piece that is shared with them off their own list, which ends that share and no other" do
    PieceShare.share(@piece, "other@example.com").open_by(@friend)
    another = PieceShare.share(@piece, "another@example.com")
    sign_in_as @friend

    delete mine_arrangement_shares_path(@piece)
    assert_response :no_content

    get arrangements_path
    assert_equal [], response.parsed_body["shared"]
    get arrangement_path(@piece)
    assert_response :forbidden
    assert_equal ENDED, response.parsed_body
    delete mine_arrangement_shares_path(@piece)
    assert_response :forbidden
    assert_equal ENDED, response.parsed_body

    sign_in_as @owner
    get arrangement_shares_path(@piece)
    assert_equal [ another.id ], response.parsed_body["shares"].pluck("id")
  end

  test "the owner has no share of their own piece to end" do
    share = PieceShare.share(@piece, "other@example.com")

    delete mine_arrangement_shares_path(@piece)

    assert_response :not_found
    assert_equal({ "error" => "That saved session is gone.", "account" => @owner.public_id }, response.parsed_body)
    assert PieceShare.exists?(share.id)
  end

  test "once the share has ended the shares of the piece answer that it ended, and anyone it was never shared with that there is no such piece" do
    share = PieceShare.share(@piece, "other@example.com")
    share.open_by(@friend)
    share.end!
    third = User.create!(email_address: "third@example.com", name: "Third", password: "a long password")

    { @friend => [ :forbidden, ENDED ], third => [ :not_found, { "error" => "That saved session is gone.", "account" => third.public_id } ] }.each do |person, (status, body)|
      sign_in_as person

      get arrangement_shares_path(@piece)
      assert_response status
      assert_equal body, response.parsed_body

      post arrangement_shares_path(@piece), params: { email_address: "third@example.com" }, as: :json
      assert_response status
      assert_equal body, response.parsed_body

      delete arrangement_share_path(@piece, share)
      assert_response status

      delete mine_arrangement_shares_path(@piece)
      assert_response status
      assert_equal body, response.parsed_body
    end

    assert_equal 1, PieceShare.count
  end

  test "sharing a piece that is deleted while the request is under way is answered as a piece that is gone, with the account, and shares nothing" do
    with_the_piece_deleted_once_found(@piece, asked_by: @owner) do
      assert_no_difference -> { PieceShare.count } do
        post arrangement_shares_path(@piece), params: { email_address: "other@example.com" }, as: :json
      end
    end

    assert_response :not_found
    assert_equal({ "error" => "That saved session is gone.", "account" => @owner.public_id }, response.parsed_body)
    assert_not Arrangement.exists?(@piece.id)
  end

  test "the piece is the one the path names, whatever the body or the query says" do
    other_piece = @owner.arrangements.create!(name: "Dawn", score: SCORE)

    post "#{arrangement_shares_path(@piece)}?arrangement_id=#{other_piece.id}&id=#{other_piece.id}",
      params: { email_address: "other@example.com", arrangement_id: other_piece.id, id: other_piece.id }, as: :json

    assert_response :created
    assert_equal @piece.id, PieceShare.sole.arrangement_id
  end

  test "everything needs a sign-in, and says so instead of redirecting" do
    share = PieceShare.share(@piece, "other@example.com")
    sign_out

    get arrangement_shares_path(@piece)
    assert_response :unauthorized
    assert_equal "Sign in to save sessions and open them again.", response.parsed_body["error"]

    post arrangement_shares_path(@piece), params: { email_address: "nobody@example.com" }, as: :json
    assert_response :unauthorized
    delete arrangement_share_path(@piece, share)
    assert_response :unauthorized
    delete mine_arrangement_shares_path(@piece)
    assert_response :unauthorized
    assert_equal 1, PieceShare.live.count
  end

  test "sharing answers in JSON when the page's CSRF token has gone stale, and shares nothing" do
    with_forgery_protection do
      post arrangement_shares_path(@piece), params: { email_address: "other@example.com" }, as: :json

      assert_response :unprocessable_entity
      assert_equal "This page is out of date. Reload it and try again.", response.parsed_body["error"]
      assert_equal 0, PieceShare.count
    end
  end

  private
    # The forgery token the page sends with every request, read where the page reads it.
    def page_token
      with_forgery_protection { get root_path }
      Nokogiri::HTML(response.body).at_css("meta[name='csrf-token']")["content"]
    end

    def with_forgery_protection
      previous, ActionController::Base.allow_forgery_protection = ActionController::Base.allow_forgery_protection, true
      yield
    ensure
      ActionController::Base.allow_forgery_protection = previous
    end
end
