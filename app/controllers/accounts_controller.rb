# The name of the account that is signed in: what other people are shown of it, in place of
# its address. The page asks with `fetch` as the signed-in person; the desktop app's shell
# asks with its device token.
class AccountsController < ApplicationController
  include AccountEndpoint

  wrap_parameters false

  def update
    if Current.user.update(name: given)
      render json: { account: Current.user.account }
    else
      render_error Current.user.errors[:name].first, :unprocessable_entity
    end
  end

  private
    # Anything but text is no name.
    def given
      params[:name].is_a?(String) ? params[:name] : ""
    end

    def request_authentication
      render_error "Sign in to give your account a name.", :unauthorized
    end
end
