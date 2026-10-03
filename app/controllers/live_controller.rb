# frozen_string_literal: true

class LiveController < InertiaController
  # The instrument plays for anyone, unless the app is set to be the owner's
  # alone. Signing in adds what is kept on the server: the uploaded library,
  # saved sessions and the agent.
  allow_unauthenticated_access unless: :owner_only?
  before_action :resume_session

  def index
    render inertia: "live/index", props: {
      samples: library,
      agent: { available: Agent.available?, model: Agent.model },
      account: Current.user&.account,
      desktopApp: desktop_app
    }
  end

  private
    # Where the desktop app is downloaded, when the site has one to offer.
    def desktop_app
      { url: download_path } if DesktopBuild.published.exists?
    end

    def library
      return [] unless Current.user

      Current.user.samples.with_attached_audio_file.order(created_at: :desc).map do |sample|
        { id: sample.id, name: sample.name, url: url_for(sample.audio_file) }
      end
    end
end
