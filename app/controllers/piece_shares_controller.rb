# Who a piece is shared with. Its owner sees them, shares the piece with an email address and
# ends a share. A person it is shared with sees none of this, and ends only their own share,
# which takes the piece off their list.
class PieceSharesController < ApplicationController
  include AccountEndpoint
  include PieceAccess

  SHARED = "This piece is shared with that address. An account that has it finds the piece under Shared with you. " \
    "No mail is sent, so tell them yourself."
  NO_SHARE = "That share has ended already."

  wrap_parameters false
  before_action :require_owner, except: :mine
  before_action :require_member, only: :mine
  before_action :require_name, only: :create

  def index
    render json: { shares: @arrangement.shares.includes(:member).order(:shared_at, :id).map(&:summary) }
  end

  # The answer is the same for every address, whether or not it has an account, so that
  # sharing cannot be used to find out who has one.
  def create
    share = PieceShare.share(@arrangement, given)

    if share.persisted?
      render json: { message: SHARED }, status: :created
    else
      render_error share.errors[:email_address].first, :unprocessable_entity
    end
  end

  # Found among this piece's own shares, whatever number was asked for.
  def destroy
    if share = @arrangement.shares.find_by(id: params[:id])
      share.end!
      head :no_content
    else
      render_error NO_SHARE, :not_found
    end
  end

  def mine
    @arrangement.shares.of(Current.user).each(&:end!)
    head :no_content
  end

  private
    # Anything but text is no address.
    def given
      params[:email_address].is_a?(String) ? params[:email_address] : ""
    end
end
