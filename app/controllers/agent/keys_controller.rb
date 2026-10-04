# The account's own API key for the agent: whose key the agent would ask with, giving the
# account one, and having it forgotten. A key comes in here and never goes out: every answer
# is what the page is shown, whose key it is and how the account's own ends.
#
# The page asks with `fetch` as the signed-in person; the desktop app's shell asks with its
# device token, and sends the key it holds so that the page there is never handed it.
class Agent::KeysController < ApplicationController
  include AccountEndpoint

  wrap_parameters false
  rate_limit to: 20, within: 3.minutes, only: :create, with: -> { render_error "Too many keys in a row. Wait a few minutes and try again.", :too_many_requests }

  def show
    render json: agent.summary
  end

  def create
    if !agent.takes_own_key?
      render_error "The agent's model here, #{Agent.model}, is not Anthropic's, so it takes no key of your own.", :unprocessable_entity
    elsif (key = Agent::Key.keep(user: Current.user, api_key: given)).persisted?
      render json: agent.summary, status: :created
    else
      render_error key.errors[:api_key].first, :unprocessable_entity
    end
  end

  def destroy
    Agent::Key.forget(Current.user)

    render json: agent.summary
  end

  private
    # Asked for anew each time: what it answers changes with the key.
    def agent
      Agent.for(Current.user)
    end

    # Anything but text is no key.
    def given
      params[:api_key].is_a?(String) ? params[:api_key] : ""
    end

    def request_authentication
      render_error "Sign in to keep an API key with your account.", :unauthorized
    end
end
