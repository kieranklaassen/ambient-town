require "test_helper"

class StationCompatTest < ActiveSupport::TestCase
  # The page's code keeps the number and raises it by hand (app/frontend/station/compat.ts,
  # held by compat.test.ts). The server reads that same line: were it written another way,
  # the site would no longer know its own number, and would hold no Mac build back.
  test "the site's number is the one the page's code pairs stations on" do
    source = Rails.root.join("app/frontend/station/compat.ts").read

    assert_kind_of Integer, StationCompat.number
    assert_operator StationCompat.number, :>=, 1
    assert_equal StationCompat.number, StationCompat.written_in(StationCompat::SOURCE)
    assert_equal [ "export const STATION_COMPAT = #{StationCompat.number}" ], source.lines(chomp: true).grep(/\bSTATION_COMPAT =/)
  end

  test "a file that is not there, or does not say the number, has none" do
    Dir.mktmpdir do |dir|
      assert_nil StationCompat.written_in(File.join(dir, "compat.ts"))
      assert_nil StationCompat.written_in(dir)

      { "export const STATION_COMPAT = 12\n" => 12, "// The number.\nexport const STATION_COMPAT = 7\nexport const OTHER = 9\n" => 7,
        "" => nil, "export const STATION_COMPAT = four\n" => nil, "// export const STATION_COMPAT = 4\n" => nil,
        "export const STATION_COMPAT = 4 + 1\n" => nil }.each do |written, number|
        file = File.join(dir, "written.ts")
        File.write file, written

        assert number == StationCompat.written_in(file), "#{written.inspect} was read as #{StationCompat.written_in(file).inspect}"
      end
    end
  end

  test "the site's number is told from an earlier and from a later one, and from none" do
    with_number(4) do
      assert StationCompat.earlier_than?(5)
      assert_not StationCompat.earlier_than?(4)
      assert_not StationCompat.earlier_than?(3)
      assert_not StationCompat.earlier_than?(nil)

      assert StationCompat.later_than?(3)
      assert_not StationCompat.later_than?(4)
      assert_not StationCompat.later_than?(5)
      assert_not StationCompat.later_than?(nil)
    end
  end

  test "a site that cannot read its number is neither earlier nor later than any" do
    with_number(nil) do
      assert_not StationCompat.earlier_than?(99)
      assert_not StationCompat.later_than?(1)
    end
  end

  private
    def with_number(number)
      held, StationCompat.number = StationCompat.number, number
      yield
    ensure
      StationCompat.number = held
    end
end
