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
      agent: Agent.for(Current.user).summary,
      account: Current.user&.account,
      desktopApp: desktop_app,
      everySignIn: Every.sign_in?
    }
  end

  private
    # Where the desktop app is downloaded, when the site has one to offer: a disk image, which
    # is what the page hands a person. The archive a copy of the app updates from is no download.
    def desktop_app
      { url: download_path } if DesktopBuild.latest
    end

    # Each sound's audio is asked for at the account's own library (LibrarySoundsController),
    # which answers the sign-in and sends the file from wherever it is kept. The desktop app
    # asks for the same list there.
    def library
      return [] unless Current.user

      Current.user.samples.with_attached_audio_file.order(created_at: :desc).map do |sample|
        sample.summary.merge(url: audio_library_sound_path(sample))
      end
    end
end
