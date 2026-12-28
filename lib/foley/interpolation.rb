# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Interpolation
    REACH = 12
    SIZE = 2 * REACH
    RATE = 384_000.0

    def self.taps(place) = Array.new(SIZE) { tap(it - REACH + 1 - place) }

    def self.tap(distance)
      angle = Math::PI * distance
      sinc(angle) * (Math.cos(angle / SIZE) ** 2)
    end

    def self.sinc(angle) = angle.zero? ? 1.0 : Math.sin(angle) / angle

    def self.level(taps, levels) = taps.each_with_index.sum(0.0) { |tap, index| tap * levels.fetch(index) }

    def initialize(rate)
      steps = (RATE / rate).ceil
      @taps = Array.new(steps) { Interpolation.taps(it.fdiv(steps)) }
    end

    def highest(levels) = @taps.map { Interpolation.level(it, levels).abs }.max.to_f

    def spread = @spread ||= @taps.map { |taps| taps.sum(&:abs) }.max.to_f
  end

  private_constant :Interpolation
end
