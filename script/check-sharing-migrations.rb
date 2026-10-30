# The way back by code and schema (DEPLOYING.md, "Sharing: other accounts, and the way back"),
# walked with data present. It fills a throwaway database through the app's own models with
# what sharing a piece adds (a name, an invitation that waits and one that was accepted, a share
# that stands, one that ended and one nobody opened, a piece last saved by the person it is
# shared with, a copy that shares its audio with the first, an upload no piece names) and with a
# deleted highest-id piece and user. Then it steps back past every migration that came after the
# four, as the way back has to, rolls the four back one at a time and forward again to this
# build's newest, and reads, each way: row counts and highest ids, PRAGMA foreign_key_check,
# PRAGMA integrity_check, that no id counter went down, that no attachment lacks its blob or its
# file, and at the end that the schema is db/schema.rb's and that a new user and a new piece get
# ids nobody had before.
#
# Run it again when a later migration touches `users` or `arrangements`. It is local only: it
# makes its own database and reaches no server.
#   rm -f <an empty folder>/check-migrations.sqlite3
#   DATABASE_URL=sqlite3:<that folder>/check-migrations.sqlite3 RAILS_ENV=test \
#     bin/rails runner script/check-sharing-migrations.rb
# It migrates that database from nothing, so the name must say what it is for. The audio it
# attaches goes to tmp/storage (the test service) and is purged at the end.
#
# The task DEPLOYING.md names for production is `db:rollback:primary`: production has four
# databases, and the bare `db:rollback` refuses there. This check has one database, as
# development and test do, and steps the same migrations through the same code.

abort "refusing to run: RAILS_ENV must be test" unless Rails.env.test?
abort "refusing to run: DATABASE_URL must be a throwaway file named check-migrations.sqlite3" unless ENV["DATABASE_URL"].to_s.end_with?("check-migrations.sqlite3")

ActiveRecord::Base.logger = nil
ActiveRecord::Migration.verbose = false

NEW = [ 2026_10_05_09_00_00, 2026_10_05_09_01_00, 2026_10_05_09_02_00, 2026_10_05_09_03_00 ].freeze
BEFORE = 2026_10_05_00_00_00
SCORE = { "id" => "ambient-live", "tracks" => [], "groups" => [ { "id" => "clips" } ] }.freeze
WAV = Rails.root.join("test/fixtures/files/tone.wav")

$checks = 0
$failed = []

def check(what, ok, detail = nil)
  $checks += 1
  $failed << what unless ok
  puts "#{ok ? '  ok  ' : '  FAIL'} #{what}#{detail ? " (#{detail})" : ''}"
end

def conn = ActiveRecord::Base.connection
def context = ActiveRecord::Base.connection_pool.migration_context

# Every migration this build has, oldest first, and the ones that came after the four: a schema
# is stepped back from its newest migration, so those go first.
def versions = context.migrations.map(&:version).sort
def later = versions.select { |version| version > NEW.last }

def tables = conn.tables.sort - %w[ schema_migrations ar_internal_metadata ]

# Row counts, highest ids and the id counters SQLite keeps, for every table there is. The
# counters are asked of `main` by name: taking a column out builds the table again through a
# temporary one, which leaves the connection a `temp.sqlite_sequence` that the bare name finds first.
def snapshot
  counted = tables.to_h do |table|
    name = conn.quote_table_name(table)
    max = conn.column_exists?(table, :id) ? conn.select_value("SELECT MAX(id) FROM #{name}") : nil
    [ table, { rows: conn.select_value("SELECT COUNT(*) FROM #{name}"), max: max } ]
  end
  { tables: counted, counters: conn.select_rows("SELECT name, seq FROM main.sqlite_sequence").to_h }
end

# What must hold after every step, whichever way it went.
def sound(step, before)
  now = snapshot
  check "#{step}: no row points at a row that is not there", conn.select_rows("PRAGMA foreign_key_check").empty?
  check "#{step}: the database is whole", conn.select_rows("PRAGMA integrity_check") == [ [ "ok" ] ]
  lacking = conn.select_value("SELECT COUNT(*) FROM active_storage_attachments a LEFT JOIN active_storage_blobs b ON b.id = a.blob_id WHERE b.id IS NULL")
  check "#{step}: no attachment lacks its blob", lacking.zero?
  %w[ Take SoundFile ].each do |kind|
    orphaned = conn.select_value("SELECT COUNT(*) FROM active_storage_attachments a LEFT JOIN #{kind.tableize} r ON r.id = a.record_id WHERE a.record_type = '#{kind}' AND r.id IS NULL")
    check "#{step}: no #{kind.tableize.tr('_', ' ')} attachment lacks its row", orphaned.zero?
  end
  missing = conn.select_values("SELECT key FROM active_storage_blobs").reject { |key| ActiveStorage::Blob.service.exist?(key) }
  check "#{step}: every blob has its file", missing.empty?, "#{conn.select_value('SELECT COUNT(*) FROM active_storage_blobs')} blobs"

  kept = before[:tables].keys & now[:tables].keys
  changed = kept.reject { |table| before[:tables][table] == now[:tables][table] }
  check "#{step}: every table that stays has the rows and the highest id it had", changed.empty?, changed.empty? ? "#{kept.size} tables" : changed.map { |t| "#{t}: #{before[:tables][t]} -> #{now[:tables][t]}" }.join("; ")
  lower = (before[:counters].keys & now[:tables].keys).select { |table| now[:counters][table].to_i < before[:counters][table].to_i }
  check "#{step}: no id counter went down", lower.empty?, lower.empty? ? before[:counters].slice("users", "arrangements").map { |t, n| "#{t} at #{now[:counters][t]}, was #{n}" }.join(", ") : lower.join(", ")
  now
end

def take(user, uid)
  user.takes.new(uid: uid).tap { |row| row.audio.attach(io: File.open(WAV), filename: "#{uid}.wav", content_type: "audio/wav") }.tap(&:save!)
end

def named(uid) = { "sampleId" => 3_000_000_001, "uid" => uid, "name" => "Take 1", "durationSec" => 1.0 }

begin
  abort "refusing to run: that database already has tables" if conn.tables.any?

  puts "From nothing to this build's schema"
  context.migrate
  check "the schema is at this build's newest migration", context.current_version == versions.last, context.current_version.to_s

  puts "Filling it through the app's own models"
  site = User.owner
  sam = User.create!(email_address: "sam@example.com", name: "Sam", password: "a password of some length")
  accepted = AccountInvitation.make("robin@example.com")
  robin = accepted.accept(name: "Robin", password: "another password of some length")
  waiting = AccountInvitation.make("pat@example.com")
  check "an invitation was accepted into an account, and one waits", robin&.persisted? && waiting.persisted? && accepted.reload.state == "accepted" && waiting.state == "waiting"

  take sam, "0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11"
  take sam, "7c1d2a90-33aa-4b1e-8d6f-5a4e1b2c3d4e" # an upload no piece names
  dusk = sam.arrangements.new(name: "Dusk", score: SCORE, takes: [ named("0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11") ])
  dusk.save_by(sam) || raise("Dusk was not saved")
  dawn = sam.arrangements.new(name: "Dawn", score: SCORE)
  dawn.save_by(sam) || raise("Dawn was not saved")

  PieceShare.share(dusk, robin.email_address).open_by(robin)
  dusk.reload.made = [ { "kind" => "note" } ]
  dusk.save_by(robin) || raise("the member's save did not go in")
  ended = PieceShare.share(dawn, robin.email_address)
  ended.open_by(robin)
  ended.end!
  PieceShare.share(dawn, "pat@example.com") # one nobody opened
  check "a piece was last saved by the person it is shared with", dusk.reload.saved_by_id == robin.id && dusk.own_revision == 0 && dusk.lock_version == 1
  check "a share stands, one ended and one was never opened", PieceShare.count == 3 && PieceShare.where.not(ended_at: nil).count == 1 && PieceShare.where(opened_at: nil).count == 1

  copy, left_out = dusk.copy_for(robin)
  blobs = ActiveStorage::Attachment.where(record_type: "Take").group(:blob_id).count
  check "a copy shares its audio with the first: two rows on one blob", copy.persisted? && left_out.empty? && blobs.values.include?(2)

  gone_piece = sam.arrangements.create!(name: "Gone", score: SCORE).tap(&:destroy!).id
  gone_user = User.create!(email_address: "gone@example.com", name: "Gone", password: "a third password of some length").tap(&:destroy!).id
  check "the highest piece and the highest user were deleted", Arrangement.maximum(:id) < gone_piece && User.maximum(:id) < gone_user, "piece #{gone_piece}, user #{gone_user}"

  filled = snapshot
  puts "  rows: #{filled[:tables].select { |_, t| t[:rows].positive? }.map { |name, t| "#{name} #{t[:rows]}" }.join(', ')}"
  before = sound("filled", filled)

  later.reverse_each do |version|
    puts "Back past #{version}, which came after the four"
    context.rollback(1)
    before = sound("back past #{version}", before)
  end
  check "the schema is at the last of the four new migrations", context.current_version == NEW.last, context.current_version.to_s

  NEW.reverse_each do |version|
    puts "Back past #{version}"
    context.rollback(1)
    before = sound("back past #{version}", before)
  end
  check "the schema is the build before's", context.current_version == BEFORE, context.current_version.to_s
  check "the two new tables are gone", (conn.tables & %w[ piece_shares account_invitations ]).empty?
  check "the four new columns are gone", !conn.column_exists?(:users, :name) && %i[ saved_by_id saved_by_revision own_revision ].none? { |column| conn.column_exists?(:arrangements, column) }
  check "the pieces kept their revisions", conn.select_rows("SELECT name, lock_version FROM arrangements ORDER BY id") == [ [ "Dusk", 1 ], [ "Dawn", 0 ], [ "Dusk", 0 ] ]

  puts "Forward again"
  context.migrate
  ActiveRecord::Base.descendants.each(&:reset_column_information)
  before = sound("forward again", before)
  check "the schema is at this build's newest migration again", context.current_version == versions.last, context.current_version.to_s
  dumped = StringIO.new.tap { |io| ActiveRecord::SchemaDumper.dump(ActiveRecord::Base.connection_pool, io) }.string
  check "the schema reads as db/schema.rb does", dumped == Rails.root.join("db/schema.rb").read

  puts "What the way back by code and schema lost, as the documents say"
  check "every share is gone", PieceShare.count.zero?
  check "every invitation is gone, the accepted one's account stays", AccountInvitation.count.zero? && User.exists?(email_address: "robin@example.com")
  check "every name is gone", User.where.not(name: nil).none?
  check "who saved, and which save was the owner's own, are gone", Arrangement.where.not(saved_by_id: nil).or(Arrangement.where.not(own_revision: nil)).none?
  dusk = Arrangement.find(dusk.id)
  check "so the member's save reads as the owner's own to a build from before", dusk.owners_revision == dusk.lock_version, "revision #{dusk.lock_version}"
  check "the copy still has its audio, on the blob it shares", User.find(robin.id).takes.first.audio.download == WAV.binread

  later_user = User.create!(email_address: "later@example.com", password: "a fourth password of some length")
  later_piece = User.find(sam.id).arrangements.create!(name: "Later", score: SCORE)
  check "a new user gets an id nobody had", later_user.id > gone_user, "#{later_user.id} after #{gone_user}"
  check "a new piece gets an id no piece had", later_piece.id > gone_piece, "#{later_piece.id} after #{gone_piece}"
  check "the site's owner is the account it was", User.owner.id == site.id
ensure
  # The audio this run put into tmp/storage. The database itself is the caller's to throw away.
  if conn.table_exists?(:active_storage_blobs)
    ActiveStorage::Attachment.delete_all
    ActiveStorage::Blob.find_each(&:purge)
  end
end

puts
puts "#{$checks} checks, #{$failed.size} failed#{$failed.empty? ? '' : ":\n  " + $failed.join("\n  ")}"
exit($failed.empty? ? 0 : 1)
