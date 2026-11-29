# frozen_string_literal: true

# The native extension, as a gem loads its own: by name, from the load
# path (where each worker's copy of it comes first).
require "bias_native/bias_native"
