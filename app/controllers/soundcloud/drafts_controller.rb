# The Draft button of the SoundCloud panel: the model the agent uses is asked for a better title,
# description and tags than the ones the page wrote from the piece's facts. Whenever this
# refuses, the page keeps its own.
class Soundcloud::DraftsController < ApplicationController
  include SoundcloudEndpoint

  # Several times what the facts of a full field and the longest text come to.
  MAX_BODY_SIZE = 64.kilobytes

  wrap_parameters false
  rate_limit to: 20, within: 1.minute, with: -> { render_error "Too many drafts. Wait a moment and try again.", :too_many_requests }
  before_action :reject_oversized_body

  rescue_from(Agent::Unavailable) { |error| render_error error.message, :service_unavailable }
  rescue_from(Soundcloud::Draft::Failed) { |error| render_error error.message, :bad_gateway }

  # The facts of the piece and the text in the panel go to the model as they came, as data.
  def create
    facts, text = params.expect(facts: {}, text: {})

    render json: Soundcloud::Draft.new(facts: facts.to_h, text: text.to_h, user: Current.user).suggestion
  end

  private
    def reject_oversized_body
      if request.raw_post.bytesize > MAX_BODY_SIZE
        render_error "The piece and its text are too large to draft from.", :unprocessable_entity
      end
    end
end
