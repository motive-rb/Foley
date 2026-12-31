# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Harmonics
    BRIGHTEST = 0.99999 # At 1, Series divides 0 by 0 where a turn starts.

    def self.below(limit, pitch) = pitch.positive? ? (limit / pitch).floor : 0

    def self.loudest(count, bright) = (1...count).sum(1.0) { bright ** it }

    def initialize(twang, count)
      @bright = twang.bright.clamp(0.0, BRIGHTEST)
      @half = twang.place / 2
      @count = count
      @scale = 0.5 / Harmonics.loudest(count, @bright)
    end

    def level(turns, left) = waves(turns, @bright * left) * left * @scale

    private def waves(turns, ratio) = wave(turns - @half, ratio) - wave(turns + @half, ratio)

    private def wave(turns, ratio)
      # Each harmonic is a fixed share of the one before it, so Series adds up hundreds
      # at the cost of one. Sines takes any list, and adds the harmonics one by one.
      Series.new(turns, ratio).sum(@count)
    end
  end

  private_constant :Harmonics
end
