class Agent::TurnsController < ApplicationController
  MAX_BODY_SIZE = 1.megabyte

  wrap_parameters false
  rate_limit to: 120, within: 1.minute, with: -> { render_error "Too many requests to the agent. Wait a moment and try again.", :too_many_requests }
  before_action :reject_oversized_body

  rescue_from(ActionController::InvalidAuthenticityToken) { render_error "This page is out of date. Reload it and try again.", :unprocessable_entity }
  rescue_from(Agent::Unavailable) { |error| render_error error.message, :service_unavailable }
  rescue_from(Agent::Turn::Failed) { |error| render_error error.message, :bad_gateway }

  def create
    turn = Agent::Turn.new(**turn_params, user: Current.user)

    if turn.valid?
      render json: turn.reply
    else
      render_error turn.errors.full_messages.to_sentence, :unprocessable_entity
    end
  end

  private
    # Read as sent: params would drop the nulls from lists inside the tools' JSON Schemas.
    def turn_params
      body = JSON.parse(request.raw_post)
      body.is_a?(Hash) ? body.slice("context", "tools", "messages").symbolize_keys : {}
    rescue JSON::ParserError
      {}
    end

    def reject_oversized_body
      if request.raw_post.bytesize > MAX_BODY_SIZE
        render_error "The conversation is too long to send. Start a new one.", :unprocessable_entity
      end
    end

    # A fetch has no use for the redirect to the login page.
    def request_authentication
      render_error "Sign in to use the agent.", :unauthorized
    end

    def render_error(message, status)
      render json: { error: message }, status: status
    end
end
