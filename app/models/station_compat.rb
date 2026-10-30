# The site's own STATION_COMPAT: the number two stations pair on. The page's code keeps it in
# app/frontend/station/compat.ts and raises it by hand, and that file says when. The server
# reads it from there, so the number is written in one place: the file is in the image beside
# the code that reads it. What the server does with it is about the Mac app. A build made for
# a later number than the site's is not handed to the app yet (DesktopBuild#held_back?), and
# a copy of the app with an earlier one is told that it needs the newer build
# (DesktopUpdatesController).
module StationCompat
  SOURCE = Rails.root.join("app/frontend/station/compat.ts")
  WRITTEN = /^export const STATION_COMPAT = (\d+)\s*$/

  class << self
    # The number a file says, or nil where there is no such file or no such line in it.
    def written_in(file)
      Integer(File.read(file)[WRITTEN, 1], exception: false)
    rescue SystemCallError
      nil
    end

    # The site's number is the earlier of the two: what carries the other is made for a
    # site that is not this one yet. Not so where either number is not known.
    def earlier_than?(other)
      number.present? && other.present? && number < other
    end

    # The site's number is the later of the two: what carries the other no longer pairs
    # with this site. Not so where either number is not known.
    def later_than?(other)
      number.present? && other.present? && number > other
    end
  end

  # The site's number, read once, when the app starts: the file changes only with a new build
  # of the site. Nil where it cannot be read, and then nothing goes by it. Tests say another.
  mattr_accessor :number, default: written_in(SOURCE)
end
