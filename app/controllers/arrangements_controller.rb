class ArrangementsController < ApplicationController
  include AccountEndpoint

  MAX_BODY_SIZE = 32.megabytes
  CHANGED_ELSEWHERE = "This session was saved from somewhere else since it was opened here."
  NAME_TAKEN = "Name is already the name of a saved session"

  wrap_parameters false
  before_action :reject_oversized_body, only: %i[ create update ]
  before_action :set_arrangement, only: %i[ show update destroy ]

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

  # A save that names the revision it started from goes in only over that
  # one: when another device has saved since, it is answered with what is
  # there now, and the person picks. A save that names none goes in as it
  # always did. A revision too large to be a count was never this session's.
  def update
    @arrangement.assign_attributes(arrangement_params)
    @arrangement.lock_version = started_from if started_from
    save @arrangement, :ok
  rescue ActiveRecord::StaleObjectError, ActiveModel::RangeError
    render json: { error: CHANGED_ELSEWHERE, current: Current.user.arrangements.summaries.find(@arrangement.id).summary }, status: :conflict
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
    rescue ActiveRecord::RecordNotUnique
      # Another save took the name after this one looked for it: the table's index refused this one.
      render_error NAME_TAKEN, :unprocessable_entity
    end

    # Read as sent: params would drop the nulls from lists inside the score.
    # A save that says nothing of audio files has none: one from an app that
    # does not know of them must not leave another save's behind, to be taken
    # for the files of sounds that happen to have the same numbers. A save is
    # its score: a request without one is refused, where it would have left
    # the session's score in place with the audio files taken from it.
    def arrangement_params
      sent.slice("name", "made", "takes").merge("score" => sent["score"], "files" => sent.fetch("files", []))
    end

    # The revision the device last saw of this session, when it says.
    def started_from
      sent["revision"] if sent["revision"].is_a?(Integer)
    end

    def sent
      @sent ||= JSON.parse(request.raw_post).then { |body| body.is_a?(Hash) ? body : {} }
    rescue JSON::ParserError
      @sent = {}
    end

    def reject_oversized_body
      if request.raw_post.bytesize > MAX_BODY_SIZE
        render_error "This session is too large to save to your account. It is still kept in this browser.", :content_too_large
      end
    end
end
