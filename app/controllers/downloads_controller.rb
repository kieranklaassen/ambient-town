# The page the desktop app is downloaded from. It asks for no sign-in: the app is for whoever
# the instrument is for.
class DownloadsController < InertiaController
  allow_unauthenticated_access unless: :owner_only?
  before_action :resume_session

  def show
    render inertia: "download/show", props: { build: offer(DesktopBuild.latest), owner: Current.user&.owner? || false }
  end

  private
    # What the page says of the build, and where its file is.
    def offer(build)
      return unless build

      { url: desktop_build_path(build), filename: build.filename, byte_size: build.byte_size, version: build.version,
        commit: build.commit.to_s.first(7).presence, chips: build.chips, notarized: build.notarized,
        updates: updates(build), published_at: build.published_at.iso8601 }
    end

    # What the page may say of how a copy of the build is kept up to date, by who the feed
    # hands the update archive to (DesktopUpdatesController): every copy, but none on a site
    # that is its owner's alone. Nil is a build the page says nothing of.
    def updates(build)
      "always" unless owner_only? || !build.updates_itself?
    end
end
