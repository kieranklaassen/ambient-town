class ArrangementsController < ApplicationController
  MAX_BODY_SIZE = 32.megabytes

  wrap_parameters false
  before_action :reject_oversized_body, only: %i[ create update ]
  before_action :set_arrangement, only: %i[ show update destroy ]

  rescue_from(ActionController::InvalidAuthenticityToken) { render_error "This page is out of date. Reload it and try again.", :unprocessable_entity }
  rescue_from(ActiveRecord::RecordNotFound) { render_error "That saved session is gone.", :not_found }

  def index
    render json: { arrangements: Current.user.arrangements.summaries.latest_first.map(&:summary) }
  end

  def show
    render json: @arrangement.document
  end

  def create
    save Current.user.arrangements.new(arrangement_params), :created
  end

  def update
    @arrangement.assign_attributes(arrangement_params)
    save @arrangement, :ok
  end

  def destroy
    @arrangement.destroy!
    head :no_content
  end

  private
    def set_arrangement
      @arrangement = Current.user.arrangements.find(params[:id])
    end

    def save(arrangement, status)
      if arrangement.save
        render json: arrangement.summary, status: status
      else
        render_error arrangement.errors.full_messages.to_sentence, :unprocessable_entity
      end
    end

    # Read as sent: params would drop the nulls from lists inside the score.
    def arrangement_params
      body = JSON.parse(request.raw_post)
      body.is_a?(Hash) ? body.slice("name", "score", "made") : {}
    rescue JSON::ParserError
      {}
    end

    def reject_oversized_body
      if request.raw_post.bytesize > MAX_BODY_SIZE
        render_error "This session is too large to save to your account. It is still kept in this browser.", :content_too_large
      end
    end

    # A fetch has no use for the redirect to the login page.
    def request_authentication
      render_error "Sign in to save sessions and open them again.", :unauthorized
    end

    def render_error(message, status)
      render json: { error: message }, status: status
    end
end
