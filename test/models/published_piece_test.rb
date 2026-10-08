require "test_helper"

class PublishedPieceTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper

  # The first four bytes are the ones the page's own encoder writes at 44.1 kHz and at 48 kHz
  # (app/frontend/audio/mp3.ts, 320 kbps). The rest are no valid text in any encoding, more
  # than one read's worth of them.
  MP3 = ("\xFF\xFB\xE0\x64".b + Random.new(31).bytes(49_996)).freeze
  OTHER_MP3 = ("\xFF\xFB\xE4\x64".b + Random.new(32).bytes(29_996)).freeze
  # A piece as Ambient Town saves one is a zip: its first four bytes are the header of a zip's
  # first file, as the page's own writer puts them (app/frontend/pages/live/zip.ts).
  AMBIENT = ("PK\x03\x04".b + Random.new(35).bytes(39_996)).freeze
  # A picture by its first bytes, whatever the form that carries it says it is.
  JPEG = ("\xFF\xD8\xFF\xE0".b + Random.new(33).bytes(3_000)).freeze
  PNG = ("\x89PNG\r\n\x1A\n".b + Random.new(34).bytes(3_000)).freeze

  UID = "2f1c9d0a-7b6e-4c35-9a41-5d8e3b7c6f10".freeze
  OTHER_UID = "9b8a7c6d-5e4f-4a3b-8c2d-1e0f9a8b7c6d".freeze
  THIRD_UID = "5e4d3c2b-1a09-4f8e-9d7c-6b5a4f3e2d1c".freeze

  # Each test keeps its files in a directory of its own: the workers run side by side.
  setup do
    @user = users(:owner)
    @held_root, @held_headroom = PublishedPiece.root, PublishedPiece.headroom
    PublishedPiece.root = @root = Pathname(Dir.mktmpdir("published", Rails.root.join("tmp")))
  end

  teardown do
    FileUtils.rm_rf @root
    PublishedPiece.root, PublishedPiece.headroom = @held_root, @held_headroom
  end

  test "a piece announced with good values is kept, not yet public, at an address made from its title" do
    piece = announce

    assert piece.persisted?
    assert piece.previously_new_record?
    assert_equal [ "receiving", 0 ], [ piece.status, piece.bytes_received ]
    assert_not piece.published?
    assert_empty PublishedPiece.published
    assert_equal [ piece ], PublishedPiece.receiving.to_a
    assert_match(/\Alow-tide-[a-z0-9]{6}\z/, piece.slug)
  end

  test "two pieces with one title have two addresses, and an address is plain letters, digits and hyphens" do
    first, second = announce, announce(users(:other))

    assert_not_equal first.slug, second.slug
    assert_match(/\Alow-tide-[a-z0-9]{6}\z/, second.slug)
    assert_match(/\Acafe-del-mar-3-a-m-[a-z0-9]{6}\z/, announce(uid: OTHER_UID, title: "Café_del  Mar: 3 a.m.!").slug)
  end

  test "a title with no plain letters has an address of random characters alone" do
    assert_match(/\A[a-z0-9]{6}\z/, announce(title: "潮").slug)
  end

  test "slices in order make the file, and the last byte publishes the piece at the address it had" do
    piece = announce
    slug = piece.slug

    assert piece.receive(StringIO.new(MP3[0, 20_000]), offset: 0, length: 20_000)
    assert_equal [ "receiving", 20_000, nil ], [ piece.status, piece.bytes_received, piece.published_at ]
    assert_empty PublishedPiece.published

    travel_to Time.utc(2026, 10, 7, 1, 2, 3)
    assert piece.receive(StringIO.new(MP3[20_000..]), offset: 20_000, length: 30_000)

    assert piece.published?
    assert_equal [ "published", 50_000, Time.utc(2026, 10, 7, 1, 2, 3) ], [ piece.status, piece.bytes_received, piece.published_at ]
    assert_equal [ piece ], PublishedPiece.published.to_a
    assert_empty PublishedPiece.receiving
    assert_equal MP3, File.binread(piece.path)
    assert_equal slug, piece.reload.slug
  end

  test "a slice out of step is refused and leaves the count, and one sent twice counts once" do
    piece = announce
    piece.receive(StringIO.new(MP3[0, 20_000]), offset: 0, length: 20_000)

    assert_not piece.receive(StringIO.new(MP3[30_000, 10_000]), offset: 30_000, length: 10_000)
    assert_not piece.receive(StringIO.new(MP3[0, 20_000]), offset: 0, length: 20_000)
    assert piece.holds?(20_000)
    assert_not piece.holds?(40_000)
    assert_equal 20_000, piece.reload.bytes_received
    assert_equal MP3[0, 20_000], File.binread(piece.path)
  end

  test "a slice counted by another request meanwhile is not counted twice" do
    piece = announce
    behind = PublishedPiece.find(piece.id)
    piece.receive(StringIO.new(MP3[0, 20_000]), offset: 0, length: 20_000)

    assert_not behind.receive(StringIO.new(MP3[0, 20_000]), offset: 0, length: 20_000)
    assert_equal 20_000, behind.bytes_received
    assert_equal MP3[0, 20_000], File.binread(piece.path)
  end

  test "a slice past the announced size, an empty one and one over 8 MB are refused" do
    piece = announce
    long = announce(users(:other), byte_size: 9.megabytes)

    assert_not piece.receive(StringIO.new(MP3 + "more"), offset: 0, length: MP3.bytesize + 4)
    assert_not piece.receive(StringIO.new(""), offset: 0, length: 0)
    assert_not long.receive(StringIO.new(MP3), offset: 0, length: 8.megabytes + 1)

    assert_equal [ 0, 0 ], [ piece.reload.bytes_received, long.reload.bytes_received ]
    assert_not File.exist?(piece.path)
    assert long.receive(StringIO.new(MP3), offset: 0, length: MP3.bytesize)
  end

  test "a published piece takes no more audio" do
    piece = publish

    assert_not piece.receive(StringIO.new(OTHER_MP3), offset: 0, length: OTHER_MP3.bytesize)
    assert_not piece.receive(StringIO.new("more"), offset: MP3.bytesize, length: 4)
    assert piece.holds?(MP3.bytesize)
    assert piece.reload.published?
    assert_equal MP3, File.binread(piece.path)
  end

  test "a first slice that begins as no MP3 does takes the piece and its file away" do
    # A WAV, a byte FF followed by one whose third bit is not set, and a tag that is not ID3.
    [ "RIFF", "\xFF\xDF\xE0\x64", "ID2\x04" ].each do |head|
      piece = announce
      bytes = head.b + MP3[4..]

      assert_not piece.receive(StringIO.new(bytes[0, 20_000]), offset: 0, length: 20_000), "#{head.b.unpack1("H*")} was taken"

      assert piece.destroyed?
      assert_not PublishedPiece.exists?(piece.id)
      assert_not File.exist?(piece.path)
    end
  end

  test "a file that begins with an ID3 tag or a frame sync is taken, a half-rate MP3 included" do
    # An ID3 tag, the page's encoder at 48 kHz, and the same encoder at 24 kHz.
    [ "ID3\x04", "\xFF\xFB\xE4\x64", "\xFF\xF3\xE4\x64" ].each_with_index do |head, n|
      piece = announce(uid: "a-piece-number-#{n}")
      bytes = head.b + MP3[4..]

      assert piece.receive(StringIO.new(bytes[0, 20_000]), offset: 0, length: 20_000), "#{head.b.unpack1("H*")} was refused"
      assert piece.receive(StringIO.new(bytes[20_000..]), offset: 20_000, length: 30_000)

      assert piece.published?
      assert_equal bytes, File.binread(piece.path)
    end
  end

  test "a piece is audio unless it is announced as playable, and no other kind is known" do
    assert_equal [ "audio", false ], [ announce.kind, announce.playable? ]
    assert_equal "audio", PublishedPiece.find_by!(uid: UID).kind

    playable = announce(uid: OTHER_UID, kind: "playable", bytes: AMBIENT)

    assert playable.persisted?
    assert_equal [ "playable", true ], [ playable.reload.kind, playable.playable? ]
    assert_equal %w[ audio playable ], PublishedPiece::KINDS

    [ "video", "Playable", "", nil ].each do |kind|
      assert_equal [ "Kind is audio or playable" ], errors_with(kind: kind), "#{kind.inspect} was taken"
    end
  end

  test "the server names a piece's file by its kind: an MP3 for audio, a piece's own file for a playable one" do
    audio, playable = announce, announce(users(:other), kind: "playable", bytes: AMBIENT)

    assert_equal @root.join(@user.id.to_s, "#{audio.id}.mp3"), audio.path
    assert_equal @root.join(users(:other).id.to_s, "#{playable.id}.ambient"), playable.path
  end

  test "a playable piece arrives in slices as audio does, and its last byte publishes it" do
    piece = announce(kind: "playable", bytes: AMBIENT)

    assert piece.receive(StringIO.new(AMBIENT[0, 15_000]), offset: 0, length: 15_000)
    assert_equal [ "receiving", 15_000 ], [ piece.status, piece.bytes_received ]
    assert_not piece.receive(StringIO.new(AMBIENT[20_000, 10_000]), offset: 20_000, length: 10_000)
    assert_empty PublishedPiece.published

    travel_to Time.utc(2026, 10, 8, 17, 0, 0)
    assert piece.receive(StringIO.new(AMBIENT[15_000..]), offset: 15_000, length: 25_000)

    assert_equal [ "published", 40_000, Time.utc(2026, 10, 8, 17, 0, 0) ], [ piece.status, piece.bytes_received, piece.published_at ]
    assert_equal [ piece ], PublishedPiece.published.to_a
    assert_equal AMBIENT, File.binread(piece.path)
    assert_equal [ "#{piece.id}.ambient" ], piece.path.dirname.children.map { |file| file.basename.to_s }
  end

  test "a playable piece's first slice that begins as no zip does takes the piece and its file away, an MP3's included" do
    # An MP3 by its frame and by its tag, a zip with nothing in it, and three of a zip's four bytes.
    [ "\xFF\xFB\xE0\x64", "ID3\x04", "PK\x05\x06", "PK\x03\x03" ].each do |head|
      piece = announce(kind: "playable", bytes: AMBIENT)
      bytes = head.b + AMBIENT[4..]

      assert_not piece.receive(StringIO.new(bytes[0, 15_000]), offset: 0, length: 15_000), "#{head.b.unpack1("H*")} was taken"

      assert piece.destroyed?
      assert piece.playable?
      assert_not PublishedPiece.exists?(piece.id)
      assert_not File.exist?(piece.path)
    end
  end

  test "an audio piece's first slice that begins as a zip does takes the piece and its file away" do
    piece = announce(bytes: AMBIENT)

    assert_not piece.receive(StringIO.new(AMBIENT[0, 15_000]), offset: 0, length: 15_000)

    assert piece.destroyed?
    assert_not piece.playable?
    assert_not PublishedPiece.exists?(piece.id)
    assert_not File.exist?(piece.path)
  end

  test "a slice for a piece that went while it was being written leaves no file" do
    piece = announce
    behind = PublishedPiece.find(piece.id)
    piece.destroy

    assert_raises(ActiveRecord::RecordNotFound) { behind.receive(StringIO.new(MP3[0, 20_000]), offset: 0, length: 20_000) }
    assert_not File.exist?(behind.path)
  end

  test "an account holds 20 published pieces, and another is refused with the numbers until one is taken down" do
    20.times { published_row }

    piece = announce

    assert_not piece.persisted?
    assert piece.no_room?
    assert_not piece.disk_full?
    assert_equal [ "Your account has 20 published pieces, and 20 is the most it can hold. Take one down to publish another." ],
      piece.errors.full_messages

    @user.published_pieces.published.first.destroy
    assert announce.persisted?
  end

  test "an account holds 250 MB of published audio, counting the piece that is announced" do
    4.times { published_row byte_size: 60.megabytes }
    published_row user: users(:other), byte_size: 60.megabytes

    piece = announce(byte_size: 11.megabytes)

    assert_not piece.persisted?
    assert piece.no_room?
    assert_equal [ "This piece is 11 MB, and your account has 10 MB left of the 250 MB it can hold. Take a piece down to make room for it." ],
      piece.errors.full_messages

    assert_not announce(byte_size: 10.megabytes + 1).persisted?
    assert announce(byte_size: 10.megabytes).persisted?
  end

  test "an unfinished publish takes none of the account's room" do
    19.times { published_row }
    announce

    assert announce(uid: OTHER_UID).persisted?
  end

  test "one piece is 60 MB at most and 1 KB at least" do
    over = announce(byte_size: 60.megabytes + 1)

    assert_not over.persisted?
    assert over.no_room?
    assert_equal [ "This piece is 60.1 MB, and a piece can be 60 MB at most, which is about 26 minutes. Publish a shorter one." ],
      over.errors.full_messages

    under = announce(byte_size: 1023)

    assert_not under.persisted?
    assert_not under.no_room?
    assert_equal [ "Byte size must be a whole number of bytes, 1 KB or more" ], under.errors.full_messages
    assert_equal [ "Byte size must be a whole number of bytes, 1 KB or more" ], errors_with(byte_size: "many")

    assert announce(byte_size: 1024).persisted?
    assert announce(uid: OTHER_UID, byte_size: 60.megabytes).persisted?
  end

  test "a playable piece has the same limits, and one that is too large is told what makes it so, not how long it is" do
    over = announce(kind: "playable", byte_size: 60.megabytes + 1)

    assert_not over.persisted?
    assert over.no_room?
    assert_equal [ "This piece is 60.1 MB, and a piece can be 60 MB at most. Its recordings and audio files are what make it that large." ],
      over.errors.full_messages

    assert_equal [ "Byte size must be a whole number of bytes, 1 KB or more" ], errors_with(kind: "playable", byte_size: 1023)

    4.times { published_row byte_size: 60.megabytes }
    full = announce(kind: "playable", byte_size: 11.megabytes)

    assert full.no_room?
    assert_equal [ "This piece is 11 MB, and your account has 10 MB left of the 250 MB it can hold. Take a piece down to make room for it." ],
      full.errors.full_messages
    assert announce(kind: "playable", byte_size: 10.megabytes).persisted?
  end

  test "a new publish takes the place of the account's unfinished one, and leaves its published piece alone" do
    published = publish
    unfinished = announce(uid: OTHER_UID, byte_size: OTHER_MP3.bytesize)
    unfinished.receive(StringIO.new(OTHER_MP3[0, 10_000]), offset: 0, length: 10_000)
    theirs = announce(users(:other))
    theirs.receive(StringIO.new(MP3[0, 20_000]), offset: 0, length: 20_000)

    piece = announce(uid: THIRD_UID)

    assert piece.persisted?
    assert_not PublishedPiece.exists?(unfinished.id)
    assert_not File.exist?(unfinished.path)
    assert published.reload.published?
    assert_equal MP3, File.binread(published.path)
    assert PublishedPiece.exists?(theirs.id)
    assert File.exist?(theirs.path)

    piece.receive(StringIO.new(MP3), offset: 0, length: MP3.bytesize)
    assert_equal 2, @user.published_pieces.published.count
  end

  test "an announcement that is refused leaves the unfinished publish as it was" do
    unfinished = announce
    unfinished.receive(StringIO.new(MP3[0, 20_000]), offset: 0, length: 20_000)

    assert_not announce(uid: OTHER_UID, title: " ").persisted?

    assert_equal 20_000, unfinished.reload.bytes_received
    assert_equal MP3[0, 20_000], File.binread(unfinished.path)
  end

  test "announcing the same uid again answers the same piece, with the bytes it holds" do
    piece = announce
    piece.receive(StringIO.new(MP3[0, 20_000]), offset: 0, length: 20_000)

    again = announce(title: "Another title")

    assert_equal piece, again
    assert_not again.previously_new_record?
    assert_equal [ 20_000, "Low tide", piece.slug ], [ again.bytes_received, again.title, again.slug ]
    assert_equal 1, PublishedPiece.count

    again.receive(StringIO.new(MP3[20_000..]), offset: 20_000, length: 30_000)
    assert announce.published?
    assert_equal 1, PublishedPiece.count
  end

  test "an unfinished publish nobody has sent to for an hour is removed when any account announces" do
    kept = publish(users(:other), uid: OTHER_UID)
    stale = announce(users(:other))
    stale.receive(StringIO.new(MP3[0, 20_000]), offset: 0, length: 20_000)

    travel 1.minute
    announce
    assert PublishedPiece.exists?(stale.id)
    assert File.exist?(stale.path)

    travel 1.hour
    announce(uid: THIRD_UID)
    assert_not PublishedPiece.exists?(stale.id)
    assert_not File.exist?(stale.path)
    assert kept.reload.published?
    assert_equal MP3, File.binread(kept.path)
  end

  test "a piece that would leave the disk with less than its floor free is refused before a byte is sent" do
    PublishedPiece.headroom = 1.exabyte

    piece = announce

    assert_not piece.persisted?
    assert piece.disk_full?
    assert_not piece.no_room?
    assert_equal [ "The server's disk has no room for a piece of that size. Try again later." ], piece.errors.full_messages
  end

  test "the floor is counted to the byte: one byte short is refused, the exact sum is taken" do
    with_free_bytes(PublishedPiece.headroom + MP3.bytesize - 1) do
      piece = announce

      assert_not piece.persisted?
      assert piece.disk_full?
    end

    with_free_bytes(PublishedPiece.headroom + MP3.bytesize) { assert announce.persisted? }
  end

  test "the disk's free space is read in bytes, as df reports the folder's disk" do
    reported = Integer(IO.popen([ "df", "-Pk", @root.to_s ], &:read).lines.last.split[3]) * 1024
    free = PublishedPiece.free_bytes

    assert_kind_of Integer, free
    assert_equal 0, free % 1024
    # Other tests write to the same disk between the two reads.
    assert_in_delta reported, free, 256.megabytes
  end

  test "where the disk's free space cannot be read, the piece is taken" do
    PublishedPiece.headroom = 1.exabyte
    PublishedPiece.root = @root.join("a-file").tap { |file| FileUtils.touch file }.join("published")

    assert announce.persisted?
  end

  test "an account with no name cannot publish, and is told where a name is set" do
    @user.update_columns(name: nil)

    piece = announce

    assert_not piece.persisted?
    assert_not piece.no_room?
    assert_equal [ "Publishing shows listeners your name, and your account has none yet. Give it one under Your name in Settings." ],
      piece.errors.full_messages
  end

  test "a title is one line of plain text, there, and no longer than the panel holds it to" do
    assert_equal "Low tide at dusk", announce(title: "  Low  tide at dusk ").title
    assert_empty errors_with(title: "t" * 100)

    assert_equal [ "Title must be one line of plain text" ], errors_with(title: "Low\ntide")
    assert_equal [ "Title must be one line of plain text" ], errors_with(title: "Low\ttide")
    assert_equal [ "Title must be one line of plain text" ], errors_with(title: "Low ‮edit")
    assert_equal [ "Title can't be blank" ], errors_with(title: "   ")
    assert_equal [ "Title can't be blank" ], errors_with(title: nil)
    assert_equal [ "Title is too long (maximum is 100 characters)" ], errors_with(title: "t" * 101)
  end

  test "a description keeps its line breaks, each as the one character the panel counted" do
    assert_equal "Two sounds.\nRecorded at dusk.\n\nFor A.", announce(description: "Two sounds.\r\nRecorded at dusk.\r\n\r\nFor A.").description
    assert_equal "", announce(uid: OTHER_UID, description: nil).description
    assert_empty errors_with(description: "d\r\n" * 2000)

    assert_equal [ "Description is too long (maximum is 4000 characters)" ], errors_with(description: "d" * 4001)
  end

  test "tags are a few short plain lines, and none given is an empty list" do
    assert_equal [], PublishedPiece.announce(@user, form.except(:tags)).tags
    assert_equal [], announce(uid: OTHER_UID, tags: nil).tags
    assert_equal [ "tape loop", "dusk" ], announce(uid: THIRD_UID, tags: [ " tape  loop ", "dusk" ]).tags
    assert_empty errors_with(tags: Array.new(12) { |n| "tag #{n}".ljust(30, "g") })

    assert_equal [ "Tags can be 12 at most" ], errors_with(tags: Array.new(13) { |n| "tag #{n}" })
    assert_equal [ "Tags can each be 30 characters at most" ], errors_with(tags: [ "g" * 31 ])
    assert_equal [ "Tags must each be one line of plain text" ], errors_with(tags: [ "am\nbient" ])
    assert_equal [ "Tags must each be one line of plain text" ], errors_with(tags: [ "ambient", "‮enod" ])
  end

  test "the wave is up to 120 whole numbers from 0 to 100, kept as numbers, and none given is an empty list" do
    assert_equal [ 0, 57, 100 ], announce(wave: %w[ 0 57 100 ]).wave
    assert_equal [], PublishedPiece.announce(@user, form(uid: OTHER_UID).except(:wave)).wave
    assert_empty errors_with(wave: Array.new(120, 100))

    [ Array.new(121, 50), [ 50, 101 ], [ -1 ], [ 12.5 ], %w[ loud ], [ [ 1 ] ] ].each do |wave|
      assert_equal [ "Wave must be at most 120 whole numbers from 0 to 100" ], errors_with(wave: wave), "#{wave.first(3).inspect} was taken"
    end
  end

  test "the uid is of the page's making, and the length is above zero and under two hours" do
    assert_equal [ "Uid is not a piece's id" ], errors_with(uid: "../etc")
    assert_equal [ "Uid is not a piece's id" ], errors_with(uid: "short")
    assert_equal [ "Uid is not a piece's id" ], errors_with(uid: "a" * 65)
    assert_empty errors_with(duration: "7199.9")

    [ 0, -1, 7200, "long", nil ].each do |duration|
      assert_equal [ "Duration must be a length in seconds, above zero and under two hours" ], errors_with(duration: duration),
        "#{duration.inspect} was taken"
    end
  end

  test "a piece is kept with both covers, and with none" do
    piece = announce(cover: upload(JPEG), cover_small: upload(JPEG[0, 1_000]))

    assert piece.persisted?
    assert_equal [ JPEG, JPEG[0, 1_000] ], [ piece.cover.download, piece.cover_small.download ]
    assert_equal [ "image/jpeg", "image/jpeg" ], [ piece.cover.content_type, piece.cover_small.content_type ]

    bare = announce(users(:other))

    assert bare.persisted?
    assert_not bare.cover.attached?
    assert_not bare.cover_small.attached?
  end

  test "a cover is a JPEG by its own bytes, and each is under its limit" do
    assert_equal [ "Cover must be a JPEG" ], errors_with(cover: upload(PNG))
    assert_equal [ "Small cover must be a JPEG" ], errors_with(cover_small: upload(PNG))
    assert_equal [ "Cover must be smaller than 2 MB" ], errors_with(cover: upload(JPEG.ljust(2.megabytes, "j")))
    assert_equal [ "Small cover must be smaller than 200 KB" ], errors_with(cover_small: upload(JPEG.ljust(200.kilobytes, "j")))
    assert_equal 0, ActiveStorage::Blob.count

    assert_empty errors_with(cover: upload(JPEG.ljust(2.megabytes - 1, "j")), cover_small: upload(JPEG.ljust(200.kilobytes - 1, "j")))
  end

  test "taking a piece down removes its row, its audio and its covers" do
    piece = publish(cover: upload(JPEG), cover_small: upload(JPEG[0, 1_000]))
    other = publish(users(:other), cover: upload(JPEG))
    keys = [ piece.cover.key, piece.cover_small.key ]
    assert keys.all? { |key| ActiveStorage::Blob.service.exist?(key) }

    perform_enqueued_jobs { piece.destroy }

    assert_not PublishedPiece.exists?(piece.id)
    assert_not File.exist?(piece.path)
    assert keys.none? { |key| ActiveStorage::Blob.service.exist?(key) }
    assert_equal [ other.cover.blob ], ActiveStorage::Blob.all.to_a
    assert_equal MP3, File.binread(other.path)
  end

  test "taking a playable piece down removes its row and its file, and leaves the account's audio piece its own" do
    audio = publish
    playable = publish(uid: OTHER_UID, kind: "playable", bytes: AMBIENT)
    assert_equal AMBIENT, File.binread(playable.path)
    assert_equal ".ambient", playable.path.extname

    playable.destroy

    assert_not PublishedPiece.exists?(playable.id)
    assert_not File.exist?(playable.path)
    assert_equal [ "#{audio.id}.mp3" ], audio.path.dirname.children.map { |file| file.basename.to_s }
    assert_equal MP3, File.binread(audio.path)
  end

  test "a removal that does not go through leaves the audio where it was" do
    piece = publish

    PublishedPiece.transaction do
      piece.destroy
      raise ActiveRecord::Rollback
    end

    assert PublishedPiece.exists?(piece.id)
    assert_equal MP3, File.binread(piece.path)
  end

  test "a piece goes with its account, audio and all" do
    published = publish
    unfinished = announce(uid: OTHER_UID)
    unfinished.receive(StringIO.new(MP3[0, 20_000]), offset: 0, length: 20_000)
    theirs = publish(users(:other))

    @user.destroy!

    assert_equal [ theirs ], PublishedPiece.all.to_a
    assert_not File.exist?(published.path)
    assert_not File.exist?(unfinished.path)
    assert_equal MP3, File.binread(theirs.path)
  end

  test "its summary is what its account is shown of it" do
    piece = announce

    assert_equal({ uid: UID, kind: "audio", status: "receiving", title: "Low tide", duration: 361.2, byte_size: 50_000,
                   bytes_received: 0, published_at: nil, published_on: nil }, piece.summary)

    travel_to Time.utc(2026, 10, 7, 1, 2, 3)
    piece.receive(StringIO.new(MP3), offset: 0, length: MP3.bytesize)

    assert_equal({ uid: UID, kind: "audio", status: "published", title: "Low tide", duration: 361.2, byte_size: 50_000,
                   bytes_received: 50_000, published_at: "2026-10-07T01:02:03Z", published_on: "7 October 2026" }, piece.summary)
  end

  test "a playable piece's summaries say that it is one, with the length of its loop and no wave" do
    travel_to Time.utc(2026, 10, 8, 17, 0, 0)
    piece = publish(kind: "playable", bytes: AMBIENT, duration: 32, wave: nil)

    assert_equal({ uid: UID, kind: "playable", status: "published", title: "Low tide", duration: 32.0, byte_size: 40_000,
                   bytes_received: 40_000, published_at: "2026-10-08T17:00:00Z", published_on: "8 October 2026" }, piece.summary)
    assert_equal({ slug: piece.slug, kind: "playable", title: "Low tide", by: "Sam", durationSec: 32.0, publishedOn: "8 October 2026",
                   wave: [], tags: [ "ambient", "tape loop" ], description: "Two sounds.\nRecorded at dusk." }, piece.public_summary)
  end

  test "its public summary is what anyone is shown: the account's name, and nothing else of the account" do
    travel_to Time.utc(2026, 10, 7, 23, 59, 59)
    piece = publish(cover: upload(JPEG))

    assert_equal({ slug: piece.slug, kind: "audio", title: "Low tide", by: "Sam", durationSec: 361.2, publishedOn: "7 October 2026",
                   wave: [ 0, 40, 100, 12 ], tags: [ "ambient", "tape loop" ], description: "Two sounds.\nRecorded at dusk." },
                 piece.public_summary)
    assert_not_includes piece.public_summary.to_json, "@"
    assert_not_includes piece.public_summary.to_json, UID
  end

  test "the public summary of a piece whose account has no name holds none" do
    piece = publish
    @user.update_columns(name: nil)

    assert_nil PublishedPiece.find(piece.id).public_summary.fetch(:by)
  end

  test "an account reads its published pieces newest first, and what they take of its limits" do
    travel_to Time.utc(2026, 10, 6, 12)
    first = publish
    travel 1.day
    second = publish(uid: OTHER_UID, bytes: OTHER_MP3)
    announce(uid: THIRD_UID)
    publish(users(:other))

    assert_equal [ second, first ], @user.published_pieces.published.newest_first.to_a
    assert_equal({ limits: { pieces: 20, bytes: 262_144_000, piece_bytes: 62_914_560 }, used: { pieces: 2, bytes: 80_000 } },
                 PublishedPiece.room_for(@user))
  end

  test "pieces published in the same instant are listed in one order, the later row first" do
    freeze_time
    first, second, third = publish, publish(users(:other)), publish(uid: OTHER_UID)

    assert_equal [ third, second, first ], PublishedPiece.published.newest_first.to_a
    assert_equal [ third, first ], @user.published_pieces.published.newest_first.to_a
  end

  test "a page of the public list is 24 pieces" do
    assert_equal 24, PublishedPiece::PER_PAGE
  end

  private
    # What the page sends to announce a piece. One that says no kind is an audio piece.
    def form(bytes = MP3, **values)
      { uid: UID, title: "Low tide", description: "Two sounds.\nRecorded at dusk.", tags: [ "ambient", "tape loop" ],
        byte_size: bytes.bytesize, duration: 361.2, wave: [ 0, 40, 100, 12 ], **values }
    end

    # A piece that was announced and has none of its audio yet, or the piece that was refused.
    # The disk's free space as a test says it, for one block.
    def with_free_bytes(bytes)
      held = PublishedPiece.method(:free_bytes)
      PublishedPiece.define_singleton_method(:free_bytes) { bytes }
      yield
    ensure
      PublishedPiece.define_singleton_method(:free_bytes, held)
    end

    def announce(user = @user, bytes: MP3, **values)
      PublishedPiece.announce(user, form(bytes, **values))
    end

    # A piece anyone can hear, or with `kind: "playable"` and a piece's bytes play: announced
    # and sent whole.
    def publish(user = @user, bytes: MP3, **values)
      announce(user, bytes: bytes, **values).tap do |piece|
        raise piece.errors.full_messages.to_sentence unless piece.persisted?

        piece.receive(StringIO.new(bytes), offset: 0, length: bytes.bytesize)
      end
    end

    # What an announcement with these values is refused for. Each is a piece of its own: the
    # same uid again would be answered with the piece that is there.
    def errors_with(**values)
      announce(uid: "an-announcement-#{@made = @made.to_i + 1}", **values).errors.full_messages
    end

    # A row as a finished publish leaves it, without its audio: the limits count rows.
    def published_row(user: @user, byte_size: 2_000)
      user.published_pieces.new(form(uid: "a-published-row-#{@made = @made.to_i + 1}", byte_size: byte_size)).tap do |piece|
        piece.assign_attributes(bytes_received: byte_size, published_at: Time.current)
        piece.save!(validate: false)
      end
    end

    # A picture as a form carries it: named and typed as a JPEG, whatever its bytes are.
    def upload(bytes)
      Rack::Test::UploadedFile.new(StringIO.new(bytes), "image/jpeg", original_filename: "cover.jpg")
    end
end
