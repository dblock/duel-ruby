# frozen_string_literal: true

module Duel
  # A project's configuration file: .duel.rb at its root, or in .config/,
  # as RuboCop and other tools look for theirs (see LOCATIONS).
  #
  #   Duel::ConfigFile.find("/app")&.load # => a Config rooted at /app
  #
  # The project's root is where the file's location starts: /app for
  # /app/.config/duel.rb. A file anywhere else (`duel --config
  # perf/settings.rb`) is rooted where it is.
  class ConfigFile
    # Where a project's configuration file may be, from its root, in the
    # order they're looked for: the first one there is the project's.
    LOCATIONS = %w[.duel.rb .config/duel.rb .config/duel/config.rb].freeze

    # The project at +root+'s configuration file, or nil if it has none.
    def self.find(root = Dir.pwd)
      path = LOCATIONS.map { |location| File.join(root, location) }.find { |candidate| File.file?(candidate) }
      new(path) if path
    end

    # The file's absolute path.
    attr_reader :path

    # Its path from the project's root: one of LOCATIONS, or for a file
    # elsewhere, its name.
    attr_reader :relative_path

    # The project's root, which the configuration's paths start from.
    attr_reader :root

    def initialize(path)
      @path = File.expand_path(path)
      @relative_path = LOCATIONS.find { |location| @path.end_with?("/#{location}") } || File.basename(@path)
      @root = File.dirname(@path, @relative_path.count("/") + 1)
    end

    # Loads the file and returns its configuration: a fresh one, rooted at
    # #root, which is Duel.config from then on (what the file's
    # Duel.configure sets up).
    def load
      Duel.config = Config.new(root)
      Kernel.load(path)
      Duel.config
    end
  end
end
