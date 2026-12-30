# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Loudening
    def self.check(loudness, peak)
      Amount.check("LUFS", loudness:)
      Amount.check("decibels", peak:)
      [loudness, peak].all?(&:finite?) || raise(ArgumentError, "reaching takes a loudness and a peak that are finite, not #{loudness} and #{peak}")
    end

    def initialize(level, loudness, peak)
      @start = level.loudness
      @loudness = loudness * 1.0
      @peak = peak * 1.0
      @tries = Tries.new(Press.new(level, @peak), @start, @loudness)
    end

    def clips
      @start.finite? || raise(ArgumentError, "silence can't be brought to a loudness, #{@loudness} LUFS or any other")
      (@tries.found || raise(ArgumentError, out_of_reach)).clips
    end

    private def out_of_reach = "can't bring the clips to #{@loudness} LUFS with nothing played above #{@peak} dBTP: the nearest they come is #{@tries.nearest.round(2)} LUFS"
  end

  private_constant :Loudening
end
