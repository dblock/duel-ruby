# frozen_string_literal: true

require "json"

# A project with a native extension, for the Bias workflow (see
# .github/workflows/bias.yml): Duel builds each version with `bundle
# exec rake compile` and compares it with itself. It has no gemspec, so
# the library is named here.
Duel.configure do |c|
  c.library = "bias_native"
end
