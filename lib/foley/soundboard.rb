# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Soundboard
    def initialize(body, rate) = @resonances = body.map { it.start(rate) }

    def call(level, *)
      # A resonance has to hear each sample once, and Ruby 4.0.6 to 4.0.10 call
      # the block of Array#sum twice for the first element when the sum starts at
      # a Float (https://bugs.ruby-lang.org/issues/22092 brought that in). So the
      # sum starts at zero, and the level is added after.
      level + @resonances.sum { it.call(level) } #: Float
    end
  end

  private_constant :Soundboard
end
