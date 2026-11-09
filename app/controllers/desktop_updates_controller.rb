# What a copy of the Mac app asks to find out whether there is a newer build of it: it says
# when it was made, for which chips and with which STATION_COMPAT, and is answered with the
# newer build's facts, or with nothing at all (204) when there is none for it. The app's shell
# asks (desktop/updater.mjs), and so does Electron's own updater, with the address it is
# handed here as `feed`.
#
# Anyone may ask: the answer says that there is a newer build, where the page is that offers
# it, and, for a caller who may download it, where the file is: the `url` the updater fetches.
class DesktopUpdatesController < ApplicationController
  include AccountEndpoint

  TOO_MANY = "Too many looks for a newer build. Wait a moment and try again."
  # The one platform there is a build for.
  PLATFORM = "darwin"

  # On a site that is its owner's alone the sign-in stands in front of this as it does in
  # front of everything else. Anywhere else nothing is asked, so a copy whose sign-in has
  # ended is answered as a copy that never signed in is, and not told to sign in.
  allow_unauthenticated_access unless: :owner_only?
  rate_limit to: 60, within: 1.minute, with: -> { render_error TOO_MANY, :too_many_requests }

  # The update archive is what a copy puts in by itself, so it is the answer wherever the
  # caller may download it. Otherwise the disk image is: the copy can only say where the newer
  # one is, and is told nothing of a file. On a site that is its owner's alone the file goes
  # to its sign-in only (DesktopBuildsController), which the updater does not send.
  def show
    return head :no_content unless params[:platform] == PLATFORM && built_at

    archive, image = [ DesktopBuild.latest_update, DesktopBuild.latest ].map do |build|
      build if build&.offered_to?(built_at, arch: params[:arch], commit: commit)
    end

    if archive && !owner_only?
      render json: told_of(archive).merge(where_to_fetch(archive))
    elsif image
      render json: told_of(image)
    else
      head :no_content
    end
  end

  private
    # It is asked by programs, the app's shell and its updater, which call themselves
    # whatever they like: none of them is turned away as a browser too old for the instrument.
    def for_any_browser?
      true
    end

    # When the copy that asks was made, or nil for one that does not say, or says no time.
    def built_at
      @built_at ||= Time.iso8601(params[:built_at].to_s)
    rescue ArgumentError
      nil
    end

    # The commit the copy was built from, or nil for one that does not say, or says none.
    def commit
      params[:commit].to_s[DesktopBuild::COMMIT]
    end

    # The copy's STATION_COMPAT, or nil for one that does not say.
    def compat
      params[:compat].to_s[/\A\d+\z/]&.to_i
    end

    # `needed` says that the copy no longer pairs with this site until it is updated.
    def told_of(build)
      build.facts.merge(page: download_url, needed: StationCompat.later_than?(compat))
    end

    # What Electron's updater reads, and where it asks: this same question again, so that it
    # is answered as the app was, and the archive's own address. Of the question, what the
    # answer was made from is carried over and nothing else.
    def where_to_fetch(archive)
      { feed: desktop_update_url(params.permit(:platform, :arch, :built_at, :compat).to_h),
        url: desktop_build_url(archive), name: archive.title, pub_date: archive.published_at.iso8601 }
    end
end
