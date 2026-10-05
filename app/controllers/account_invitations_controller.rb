# The invitations accounts are made by. The site's owner makes one for an email address, sees
# the ones there are, and cancels one that waits. No mail goes out: the answer to making one
# carries its address, once, for the owner to send on by their own means, and nothing asked
# here afterwards gives it again.
class AccountInvitationsController < ApplicationController
  include AccountEndpoint

  OWNER_ONLY = "Only the site's owner makes invitations."
  OWNERS_ALONE = "This site is set to be its owner's alone, so there are no invitations here."
  NONE_WAITS = "No invitation waits there any more."

  wrap_parameters false
  before_action :require_owner

  def index
    render json: { invitations: AccountInvitation.newest_first.includes(:user).map(&:summary) }
  end

  # The address is this site's as the owner's browser reached it, with the token after the #,
  # which a browser sends to no server.
  def create
    invitation = AccountInvitation.make(given)

    if invitation.persisted?
      render json: invitation.summary.merge(address: "#{request.base_url}/join##{invitation.token}"), status: :created
    else
      render_error invitation.errors[:email_address].first, :unprocessable_entity
    end
  end

  # One that was accepted is the record of an account and stays.
  def destroy
    if invitation = AccountInvitation.unaccepted.find_by(id: params[:id])
      invitation.destroy!
      head :no_content
    else
      render_error NONE_WAITS, :not_found
    end
  end

  private
    # Invitations are the site owner's, and a site that is its owner's alone makes no account
    # for anyone else.
    def require_owner
      if !Current.user.owner?
        render_error OWNER_ONLY, :forbidden
      elsif owner_only?
        render_error OWNERS_ALONE, :forbidden
      end
    end

    # Anything but text is no address.
    def given
      params[:email_address].is_a?(String) ? params[:email_address] : ""
    end

    def request_authentication
      render_error "Sign in to make invitations.", :unauthorized
    end
end
