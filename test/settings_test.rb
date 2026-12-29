require_relative "test_helper"
require "tmpdir"

class SettingsTest < Minitest::Test
  def with_settings_file(contents)
    Dir.mktmpdir do |dir|
      path = File.join(dir, "settings.json")
      File.write(path, contents) unless contents.nil?
      yield path
    end
  end

  def test_a_valid_file_is_laid_over_the_defaults
    with_settings_file('{"recording": {"fps": 60}}') do |path|
      assert_equal 60, Settings.load(path).recording.fps
    end
  end

  def test_a_missing_file_uses_the_defaults
    with_settings_file(nil) do |path|
      assert_equal SETTINGS.recording.fps, Settings.load(path).recording.fps
    end
  end

  def test_a_broken_file_is_ignored_and_the_defaults_are_used
    with_settings_file('{"recording": {"fps": 60,}}') do |path|
      settings = nil
      out, = capture_io { settings = Settings.load(path) }
      assert_equal SETTINGS.recording.fps, settings.recording.fps
      assert_includes out, "Ignoring #{path}"
    end
  end
end
