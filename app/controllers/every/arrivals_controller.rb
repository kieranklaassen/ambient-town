# The Every door's email field, and the list of who the door let in. A new person types an
# address: the site makes a free Every account for it, with the door's tags, and lets the
# browser in. An address Every already holds is sent to "Sign in with Every". The owner
# reads the list.
class Every::ArrivalsController < ApplicationController
  include EveryDoor

  NOT_AN_ADDRESS = "That does not look like an email address."
  TOO_MANY = "Too many tries. Try again in a minute."
  KNOWN = "That address has an Every account. Sign in with Every to come in."
  FULL = "No more new Every accounts are made here today. Sign in with Every, or a code, still lets you in."
  REFUSED = "Every did not take that address. A code still lets you in."
  UNREACHABLE = "Every could not be reached. A code still lets you in."

  stands_at_the_door only: :create
  skip_forgery_protection only: :create
  # Another site's form would spend a visitor's tries for them, so that is asked before a
  # try is counted.
  before_action :require_this_site, only: :create
  rate_limit to: 5, within: 1.minute, only: :create, with: -> { turn_away_at_field TOO_MANY }
  before_action :require_owner, only: :index

  rescue_from(Every::Error) { turn_away_at_field REFUSED }
  rescue_from(Every::Unreachable) { turn_away_at_field UNREACHABLE }

  # The counts, then one entry a line, oldest first, as text to copy. It is the owner's
  # whatever the door's state.
  def index
    render plain: [ EveryArrival.summary, *EveryArrival.oldest_first.map(&:to_s) ].join("\n")
  end

  # Every is asked first whether it holds the address, and an account is made only for one
  # it does not. Every can still say the address is taken, when someone made the account in
  # between: that is an address it holds.
  def create
    address = EveryArrival.address_in(params.permit(:email_address)[:email_address])
    every = Every::Client.new

    if address.nil?
      turn_away_at_field NOT_AN_ADDRESS
    elsif every.known?(address)
      turn_away_to_sign_in
    elsif full?
      turn_away_at_field FULL
    elsif every.make_account(address) == :taken
      turn_away_to_sign_in
    else
      let_in(address, "made") || turn_away_at_field(REFUSED)
    end
  end

  private
    def require_owner
      head :not_found unless Current.user.owner?
    end

    # The day's ceiling on accounts made (Every::ACCOUNTS_A_DAY), counted from the list.
    def full?
      (EveryArrival.made_in_the_last_day >= Every::ACCOUNTS_A_DAY).tap do |full|
        Rails.logger.error "Every door: the day's ceiling of #{Every::ACCOUNTS_A_DAY} accounts is reached, so none was made." if full
      end
    end

    def turn_away_at_field(sentence)
      turn_away sentence, by: :email_address, on_landing_page: typed_on_landing_page?
    end

    def turn_away_to_sign_in
      turn_away KNOWN, by: :every, on_landing_page: typed_on_landing_page?
    end

    def typed_on_landing_page?
      params[:from] == LANDING_PAGE
    end
end
