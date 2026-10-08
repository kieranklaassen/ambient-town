# The account's library, as a page or the desktop app asks for it with `fetch`: the list,
# a sound added to it, one taken out, and a sound's audio. It is the same library the
# Rails page uploads to with its form (SamplesController), so a sound added from one
# machine is listed on every other that is signed in to the account.
class LibrarySoundsController < ApplicationController
  include AccountEndpoint

  SIGNED_OUT = "Sign in to use your library."
  NOT_THERE = "That sound is not in your library. It may have been deleted already."

  # A sound whose file is gone is as far out of reach as one the library never had.
  rescue_from(ActiveRecord::RecordNotFound, ActionController::MissingFile) { render_error NOT_THERE, :not_found }

  def index
    render json: { samples: list }
  end

  # The answer is the sound as the list has it, and the list as it now stands, so that the
  # page that added it shows the same as one that asks afterwards.
  def create
    sample = Current.user.samples.new(name: params[:name].presence)
    sample.audio_file.attach(params[:audio]) if params[:audio].respond_to?(:tempfile)

    if sample.save
      render json: { sample: summary(sample), samples: list }, status: :created
    else
      render_error sample.errors.full_messages.to_sentence, :unprocessable_entity
    end
  rescue SystemCallError, ActiveStorage::IntegrityError, *ObjectStore.errors
    not_stored sample
  end

  def destroy
    Current.user.samples.find(params[:id]).destroy!
    render json: { samples: list }
  end

  # As the audio it is, under its own name: the page plays it, and saves it with a piece
  # that uses it.
  def audio
    sample = Current.user.samples.find(params[:id])
    raise ActionController::MissingFile, "no audio" unless sample.audio_file.attached?

    send_audio sample.audio_file, type: sample.audio_file.content_type, filename: sample.audio_file.filename.to_s
  end

  private
    def request_authentication
      render_error SIGNED_OUT, :unauthorized
    end

    def list
      Current.user.samples.with_attached_audio_file.order(created_at: :desc).map { |sample| summary(sample) }
    end

    def summary(sample)
      sample.summary.merge(url: audio_library_sound_path(sample))
    end
end
