# frozen_string_literal: true

require "mkmf"

$CFLAGS << " -O3 -std=c99 -Wall" # rubocop:disable Style/GlobalVars -- mkmf's API
create_makefile("bias_native/bias_native")
