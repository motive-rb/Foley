# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Place
    TAP = 1 << 15
    SAMPLE = 1 << 13
    SPREAD = 2.4 # TAP * SAMPLE * SPREAD has to stay below 2 ** 30, all that Lanes has room for.
    ERROR = ((SPREAD / SAMPLE) + (Interpolation::SIZE / TAP.to_f)) / 2

    def self.least(share) = ((share - ERROR) * TAP * SAMPLE).floor

    def self.most(near) = (near / TAP / SAMPLE) + ERROR

    def initialize(taps) = @taps = taps

    def lanes = @lanes ||= Lanes.of(@taps.reverse.map { (it * TAP).round })

    def spread = @spread ||= @taps.sum(&:abs)

    def level(levels) = @taps.each_with_index.sum(0.0) { |tap, index| tap * levels.fetch(index) }.abs
  end

  private_constant :Place
end
