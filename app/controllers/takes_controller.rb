# The audio of recorded takes that saved sessions use. The page uploads a take
# the account lacks before it saves a session that names it, and fetches one
# this browser lacks when it opens such a session.
class TakesController < ApplicationController
  include AccountEndpoint

  rescue_from(ActiveRecord::RecordNotFound) { render_error "The audio of that take is not in your account.", :not_found }

  def index
    render json: { takes: Current.user.takes.pluck(:uid) }
  end

  def show
    take = Current.user.takes.find_by!(uid: params[:uid])
    send_audio take.audio, type: "audio/wav", filename: "#{take.uid}.wav"
  end

  # Uploading a take the account already has changes nothing: a take never
  # changes once it is recorded.
  def create
    take = Current.user.takes.find_or_initialize_by(uid: params[:uid].to_s)
    return render json: { uid: take.uid } if take.persisted?

    take.audio.attach(params[:audio]) if params[:audio].respond_to?(:tempfile)
    if take.save
      render json: { uid: take.uid }, status: :created
    elsif take.errors.of_kind?(:uid, :taken)
      # Sent twice at once: the other upload went in after this one looked for the take.
      render json: { uid: take.uid }
    else
      render_error take.errors.full_messages.to_sentence, :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotUnique
    render json: { uid: take.uid }
  rescue SystemCallError, ActiveStorage::IntegrityError
    not_stored take
  end
end
