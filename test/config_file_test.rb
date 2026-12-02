# frozen_string_literal: true

require_relative "test_helper"

class ConfigFileTest < DuelTest
  cover "Duel::ConfigFile*"

  def write(path, content = "")
    full = File.join(tmpdir, path)
    FileUtils.mkdir_p(File.dirname(full))
    File.write(full, content)
    full
  end

  def found = Duel::ConfigFile.find(tmpdir)&.relative_path

  # .duel.rb, then .config/duel.rb, then .config/duel/config.rb: the
  # first one there.
  def test_find
    assert_nil found
    FileUtils.mkdir_p(File.join(tmpdir, ".duel.rb"))

    assert_nil found, "a directory isn't one"
    write(".config/duel/config.rb")

    assert_equal ".config/duel/config.rb", found
    write(".config/duel.rb")

    assert_equal ".config/duel.rb", found
    FileUtils.rm_rf(File.join(tmpdir, ".duel.rb"))
    write(".duel.rb")

    assert_equal ".duel.rb", found
    assert_equal File.join(tmpdir, ".duel.rb"), Duel::ConfigFile.find(tmpdir).path
  end

  def test_find_looks_here_by_default
    write(".config/duel.rb")

    assert_equal File.realpath(File.join(tmpdir, ".config", "duel.rb")), File.realpath(Dir.chdir(tmpdir) { Duel::ConfigFile.find.path })
  end

  # A file in one of its places is the project's, at the root the place
  # starts from. One anywhere else is rooted where it is.
  def test_root
    {".duel.rb" => "", ".config/duel.rb" => "", ".config/duel/config.rb" => "", "perf/settings.rb" => "perf",
     "perf/duel.rb" => "perf", "perf/.config/x.rb" => "perf/.config", "perf/duel/config.rb" => "perf/duel"}.each do |path, root|
      file = Duel::ConfigFile.new(File.join(tmpdir, "app", path))

      assert_equal [File.join(tmpdir, "app", path), File.join(tmpdir, "app", root).chomp("/"), File.join(tmpdir, "app", path).delete_prefix("#{File.join(tmpdir, "app", root).chomp("/")}/")],
        [file.path, file.root, file.relative_path], path
    end
    assert_equal ["/", ".duel.rb"], [Duel::ConfigFile.new("/.duel.rb").root, Duel::ConfigFile.new("/.duel.rb").relative_path].map { |s| s.tr("\\", "/").sub(/\A[A-Z]:/i, "") }
  end

  def test_a_relative_path_is_from_here
    file = Dir.chdir(tmpdir) { Duel::ConfigFile.new(".config/duel.rb") }

    assert_equal [File.realpath(tmpdir), ".config/duel.rb"], [File.realpath(file.root), file.relative_path]
    assert_equal file.path, File.expand_path(file.path), "absolute"
  end

  # Loads the file into a configuration rooted at the project's root,
  # which is Duel.config from then on.
  def test_load
    path = write(".config/duel.rb", %(Duel.configure { |c| c.benchmarks = "perf/*.rb" }\n))
    config = Duel::ConfigFile.new(path).load

    assert_same config, Duel.config
    assert_equal [tmpdir, "perf/*.rb"], [config.root, config.benchmarks]
  ensure
    Duel.config = nil
  end
end
