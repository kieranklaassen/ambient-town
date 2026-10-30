# The desktop app as a file to download: what `npm run desktop:package` makes on a Mac, kept
# on the server's own disk. There are two kinds. The disk image is what a person downloads,
# and the download page offers it. The update archive is the same app as a zip, which a copy
# of the app fetches by itself to put a newer build in (DesktopUpdatesController). The machine
# a file was built on announces it by the SHA-256 of its bytes and sends it in slices, each at
# its byte offset, the way a piece on its way to SoundCloud arrives (SoundcloudUpload). When
# the last slice is in and the file is the one that was announced, it is published and the
# one of its kind before it goes: the server keeps one of each.
class DesktopBuild < ApplicationRecord
  IMAGE = "image"
  UPDATE = "update"
  # A file of each kind: how its name ends, the plain name it has to be, with no path in it,
  # and what it is sent as. A row from before there were two kinds is a disk image.
  EXTENSIONS = { IMAGE => "dmg", UPDATE => "zip" }.freeze
  FILENAMES = EXTENSIONS.transform_values { |extension| /\A[A-Za-z0-9][A-Za-z0-9._-]{0,99}\.#{extension}\z/ }.freeze
  CONTENT_TYPES = { IMAGE => "application/x-apple-diskimage", UPDATE => "application/zip" }.freeze
  SHA256 = /\A[0-9a-f]{64}\z/
  COMMIT = /\A[0-9a-f]{7,40}\z/
  # What the app was built for, as the page says it.
  CHIPS = { "universal" => "Apple and Intel chips", "arm64" => "Apple chips", "x64" => "Intel chips" }.freeze
  # How a build says it is signed (desktop/package.mjs): with a Developer ID, by the Mac that
  # built it alone, or not at all.
  SIGNED = %w[ developer-id ad-hoc none ].freeze

  # What a pass is signed for, so that no other signed id of a build passes for one, and how
  # long it is good for: the app asks for a new one each time it looks.
  PASS = :update_pass
  PASS_LASTS = 1.hour

  # What the app's own updater shows a newer build under.
  APP = "Ambient Town"

  # The app with the page and the plug-in host in it is a few hundred megabytes.
  BYTE_LIMIT = 1.gigabyte
  # A slice is held by the proxy in front and by the web server before it is written here, so
  # it is kept small: the machine the server runs on is shared.
  SLICE_LIMIT = 16.megabytes

  NO_ROOM = "The server's disk has no room for a file of that size."

  # Builds are plain files beside the databases, on the one volume the server keeps. Tests
  # keep theirs elsewhere.
  mattr_accessor :root, default: Rails.root.join("storage/desktop_builds")
  # What a new build has to leave free on that disk. The databases are on it too, and a full
  # disk stops them.
  mattr_accessor :headroom, default: 500.megabytes

  # An announcement that names no kind is a disk image's, as every one was before there were two.
  normalizes :kind, with: ->(kind) { kind.presence || IMAGE }, apply_to_nil: true

  validates :kind, inclusion: { in: EXTENSIONS.keys, message: "must be image or update" }
  validate :filename_must_be_of_its_kind
  validates :sha256, format: { with: SHA256, message: "must be the SHA-256 of the file, in hex" }, uniqueness: true
  validates :byte_size, numericality: { only_integer: true, greater_than: 0, less_than_or_equal_to: BYTE_LIMIT,
    message: "must be a number of bytes up to #{BYTE_LIMIT / 1.megabyte} MB" }
  validates :version, presence: true, length: { maximum: 40 }
  validates :commit, format: { with: COMMIT, message: "must be a git commit" }, allow_blank: true
  validates :arch, inclusion: { in: CHIPS.keys, message: "must be universal, arm64 or x64" }
  validates :compat, numericality: { only_integer: true, greater_than: 0, message: "must be a whole number" }, allow_nil: true
  validates :signed, inclusion: { in: SIGNED, message: "must be developer-id, ad-hoc or none" }, allow_blank: true
  validate :built_at_must_be_a_time
  validate :disk_must_have_room, on: :create

  after_destroy :remove_file

  scope :published, -> { where.not(published_at: nil) }
  scope :receiving, -> { where(published_at: nil) }
  scope :images, -> { where(kind: IMAGE) }
  scope :update_archives, -> { where(kind: UPDATE) }

  class << self
    # The one the download page offers: the disk image.
    def latest
      images.published.order(:published_at, :id).last
    end

    # The one a copy of the app updates itself from.
    def latest_update
      update_archives.published.order(:published_at, :id).last
    end

    # The update archive a pass names, or nil: for a pass that was not made here, one that
    # has ended, and one whose archive has since been replaced.
    def for_pass(pass)
      update_archives.published.find_signed(pass, purpose: PASS) if pass.is_a?(String)
    end

    # The build these attributes announce. A file is known by its SHA-256, so one announced
    # before is the same build: a run that was cut off carries on from the bytes the server
    # holds, and one that got through has nothing left to send. A new one takes the place of
    # any of its kind that is still arriving, once it is known to be a build the server could
    # take: an announcement with something wrong in it is not saved and leaves the bytes it
    # holds alone. The other kind is left as it is: the disk image and the update archive of
    # one build are sent one after the other, and neither is in the other's way. Whether the
    # disk has room is asked last, when what was arriving is out of the way: a build that was
    # given up half sent must not be what keeps the next one out.
    def announce(attributes)
      find_by(sha256: attributes[:sha256].to_s)&.settled || new(attributes).tap do |build|
        next unless build.valid?(:announcement)

        build.others_of_its_kind.receiving.destroy_all
        build.save
      end
    rescue ActiveRecord::RecordNotUnique
      find_by!(sha256: attributes[:sha256].to_s)
    end

    # How many bytes the disk the builds are on has free, or nil where that cannot be told.
    def free_bytes
      FileUtils.mkdir_p root
      report = IO.popen([ "df", "-Pk", root.to_s ], err: File::NULL, &:read)

      Integer(report.lines.last.split[3]) * 1024 if $?.success?
    rescue SystemCallError, ArgumentError, NoMethodError
      nil
    end
  end

  def published?
    published_at.present?
  end

  def status
    published? ? "published" : "receiving"
  end

  def chips
    CHIPS.fetch(arch)
  end

  def extension
    EXTENSIONS.fetch(kind)
  end

  def content_type
    CONTENT_TYPES.fetch(kind)
  end

  # What the machine that sends it is told of it.
  def summary
    { id: id, status: status, kind: kind, filename: filename, byte_size: byte_size, bytes_received: bytes_received, sha256: sha256,
      version: version, commit: commit, arch: arch, notarized: notarized, built_at: built_at&.iso8601(3), compat: compat,
      published_at: published_at&.iso8601 }
  end

  # What a copy of the app is told of it, when it is the newer one. The time it was made is
  # written as the build's own stamp writes it, to the millisecond.
  def facts
    { version: version, commit: commit.presence, built_at: built_at&.iso8601(3), published_at: published_at.iso8601,
      notarized: notarized, compat: compat }
  end

  # Whether a copy of this disk image can keep itself up to date. Apple has checked it, so
  # it is signed with a Developer ID, which is what the app's own updater puts in, and the
  # site holds a published update archive, which says that builds come here with one. It
  # need not be this image's own: a copy updates from the archive of a later build. Who is
  # handed that archive is the controllers' to say (DesktopUpdatesController).
  def updates_itself?
    notarized && self.class.latest_update.present?
  end

  # What the app's updater calls it: the app, its version and the commit it was built from.
  def title
    [ APP, version, ("(#{commit.first(7)})" if commit.present?) ].compact.join(" ")
  end

  # The file is named by the server alone: the row's number, and the ending of its kind.
  def path
    root.join("#{id}.#{extension}")
  end

  # The builds of the same kind, this one left out: the ones a new build takes the place of.
  def others_of_its_kind
    self.class.where(kind: kind).where.not(id: id)
  end

  # When it was made, which is what says that one build is newer than another. A row from
  # before a build said when it was made is placed by when it was published.
  def made_at
    built_at || published_at
  end

  # Whether this is the newer build for a copy of the app that was made at that time, from
  # that commit, and runs on that chip: it was made later, it runs there too, and it is not
  # the copy's own build.
  def newer_than?(time, arch:, commit: nil)
    made_at > time && runs_on?(arch) && !same_build?(commit)
  end

  # Whether such a copy is told of it: the newer build, unless it is held back.
  def offered_to?(time, arch:, commit: nil)
    newer_than?(time, arch: arch, commit: commit) && !held_back?
  end

  # A build that did not say when it was made is placed by when it was published, which is
  # after it was made: a copy of that very build would be told of itself. Such a build is
  # known by its commit, the short form of one standing for the long.
  def same_build?(other)
    built_at.nil? && commit.present? && other.present? && (commit.start_with?(other) || other.start_with?(commit))
  end

  # A universal build runs on either chip, and one made for a chip on that chip alone.
  def runs_on?(chip)
    arch == "universal" || arch == chip
  end

  # A build made for a later STATION_COMPAT than the site's own is not offered yet: the site
  # it pairs with is not deployed, and a copy that took it could no longer pair with this one.
  # Where either number is not known, nothing is held back.
  def held_back?
    StationCompat.earlier_than?(compat)
  end

  # A signed name for this update archive, good for an hour. Whoever shows it is handed the
  # file without the early access code or a sign-in: it is how the app's updater, which
  # sends neither, fetches what the app itself was told of (DesktopUpdatesController).
  def pass
    signed_id(purpose: PASS, expires_in: PASS_LASTS)
  end

  # Whether that is a pass for this very build.
  def passed_by?(pass)
    self.class.for_pass(pass) == self
  end

  # Writes a slice where it belongs and counts it. A slice is taken only where the server's
  # count stands, so two runs sending the same build cannot interleave: the one that is out
  # of step is refused, and the controller says where to carry on from. The last slice
  # publishes the build, or throws it away when the bytes are not the announced file.
  def receive(slice, offset:, length:)
    return false unless !published? && length.between?(1, SLICE_LIMIT) && offset == bytes_received && offset + length <= byte_size

    stage slice, offset, length
    count_received(offset + length, on_top_of: offset).tap do |counted|
      finish if counted && bytes_received == byte_size
    end
  end

  # Whether the file up to this byte is in already, so that a slice sent twice is answered as
  # if it had just been written.
  def holds?(upto)
    upto <= bytes_received
  end

  # A build whose last slice was counted and never checked, because the server stopped in
  # between, is checked when it is announced again: no slice is left to send that would do
  # it. Answers the build, or nothing when its bytes were not the file and it went.
  def settled
    finish if !published? && bytes_received == byte_size

    self unless destroyed?
  end

  private
    # Written where it belongs in the file, so that the same slice arriving twice lands on itself.
    def stage(slice, offset, length)
      FileUtils.mkdir_p root

      File.open(path, File::WRONLY | File::CREAT | File::BINARY) do |file|
        file.seek offset
        IO.copy_stream slice, file, length
      end
    end

    # Counted only on top of what was held when the slice was taken: of two requests carrying
    # the same slice, one counts it, and the last slice finishes the build once.
    def count_received(received, on_top_of:)
      counted = self.class.receiving.where(id: id, bytes_received: on_top_of)
        .update_all(bytes_received: received, updated_at: Time.current) == 1

      reload
      counted
    end

    # The whole file is in. If it is the file that was announced it is the one of its kind
    # from now on, and every other build of that kind goes: a new disk image leaves the update
    # archive where it is, and the other way round. If it is not, nobody is handed it: a file
    # that was cut or changed on its way here is no app to open.
    def finish
      if path.file? && Digest::SHA256.file(path).hexdigest == sha256
        update!(published_at: Time.current)
        others_of_its_kind.destroy_all
      else
        destroy
      end
    end

    def remove_file
      FileUtils.rm_f path
    end

    # A disk image is named as a .dmg file and an update archive as a .zip file. A kind
    # there is none of has no name to be held to, and is refused for itself.
    def filename_must_be_of_its_kind
      return unless EXTENSIONS.key?(kind)

      errors.add(:filename, "must be the name of a .#{extension} file") unless FILENAMES.fetch(kind).match?(filename.to_s)
    end

    # What an announcement says for when the build was made is cast to a time as well as it
    # can be, and to none when it cannot: a build that said when it was made would be kept as
    # one made at another time, or as one that did not say. So what was said is read here as
    # the build's stamp writes it, and refused, in words, when it is not that.
    def built_at_must_be_a_time
      said = built_at_before_type_cast
      return if !built_at_came_from_user? || said.blank? || said.acts_like?(:time)

      Time.iso8601(said.to_s)
    rescue ArgumentError
      errors.add(:built_at, "must be a time, written as ISO 8601")
    end

    def disk_must_have_room
      free = self.class.free_bytes

      errors.add(:base, NO_ROOM) if free && byte_size.is_a?(Integer) && free < byte_size + headroom
    end
end
