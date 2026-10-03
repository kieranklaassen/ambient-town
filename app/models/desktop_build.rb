# The desktop app as a file to download: the Mac disk image `npm run desktop:package` makes,
# kept on the server's own disk and offered on the download page. The machine it was built on
# announces it by the SHA-256 of its bytes and sends it in slices, each at its byte offset, the
# way a piece on its way to SoundCloud arrives (SoundcloudUpload). When the last slice is in
# and the file is the one that was announced, it is published and the build before it goes:
# the server keeps one.
class DesktopBuild < ApplicationRecord
  FILENAME = /\A[A-Za-z0-9][A-Za-z0-9._-]{0,99}\.dmg\z/
  SHA256 = /\A[0-9a-f]{64}\z/
  COMMIT = /\A[0-9a-f]{7,40}\z/
  # What the app was built for, as the page says it.
  CHIPS = { "universal" => "Apple and Intel chips", "arm64" => "Apple chips", "x64" => "Intel chips" }.freeze
  CONTENT_TYPE = "application/x-apple-diskimage"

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

  validates :filename, format: { with: FILENAME, message: "must be the name of a .dmg file" }
  validates :sha256, format: { with: SHA256, message: "must be the SHA-256 of the file, in hex" }, uniqueness: true
  validates :byte_size, numericality: { only_integer: true, greater_than: 0, less_than_or_equal_to: BYTE_LIMIT,
    message: "must be a number of bytes up to #{BYTE_LIMIT / 1.megabyte} MB" }
  validates :version, presence: true, length: { maximum: 40 }
  validates :commit, format: { with: COMMIT, message: "must be a git commit" }, allow_blank: true
  validates :arch, inclusion: { in: CHIPS.keys, message: "must be universal, arm64 or x64" }
  validate :disk_must_have_room, on: :create

  after_destroy :remove_file

  scope :published, -> { where.not(published_at: nil) }
  scope :receiving, -> { where(published_at: nil) }

  class << self
    # The one the download page offers.
    def latest
      published.order(:published_at, :id).last
    end

    # The build these attributes announce. A file is known by its SHA-256, so one announced
    # before is the same build: a run that was cut off carries on from the bytes the server
    # holds, and one that got through has nothing left to send. A new one takes the place of
    # any that is still arriving, once it is known to be a build the server could take: an
    # announcement with something wrong in it is not saved and leaves the bytes it holds alone.
    # Whether the disk has room is asked last, when what was arriving is out of the way: a
    # build that was given up half sent must not be what keeps the next one out.
    def announce(attributes)
      find_by(sha256: attributes[:sha256].to_s)&.settled || new(attributes).tap do |build|
        next unless build.valid?(:announcement)

        receiving.destroy_all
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

  # What the machine that sends it is told of it.
  def summary
    { id: id, status: status, filename: filename, byte_size: byte_size, bytes_received: bytes_received, sha256: sha256,
      version: version, commit: commit, arch: arch, notarized: notarized, published_at: published_at&.iso8601 }
  end

  # The file is named by the server alone.
  def path
    root.join("#{id}.dmg")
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

    # The whole file is in. If it is the file that was announced it is the one to download from
    # now on, and every other build goes. If it is not, nobody is handed it: a file that was
    # cut or changed on its way here is no app to open.
    def finish
      if path.file? && Digest::SHA256.file(path).hexdigest == sha256
        update!(published_at: Time.current)
        self.class.where.not(id: id).destroy_all
      else
        destroy
      end
    end

    def remove_file
      FileUtils.rm_f path
    end

    def disk_must_have_room
      free = self.class.free_bytes

      errors.add(:base, NO_ROOM) if free && byte_size.is_a?(Integer) && free < byte_size + headroom
    end
end
