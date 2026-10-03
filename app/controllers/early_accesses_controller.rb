class EarlyAccessesController < ApplicationController
  WRONG = "That is not the password."
  TOO_MANY = "Too many attempts. Try again later."

  allow_without_early_access
  allow_unauthenticated_access
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { refuse TOO_MANY }

  def new
    return redirect_to root_url if early_access?

    render inertia: "auth/early-access"
  end

  def create
    if EarlyAccess.unlocked_by?(params[:password])
      grant_early_access
      redirect_to session.delete(:return_to_after_early_access) || root_url
    else
      refuse WRONG
    end
  end

  private
    def refuse(message)
      redirect_to new_early_access_path, inertia: { errors: { password: message } }
    end
end
