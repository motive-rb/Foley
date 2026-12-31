# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Interpolation
    REACH = 12
    SIZE = 2 * REACH
    RATE = 384_000.0

    def self.taps(place)
      # The example filter in ITU-R BS.1770, with 12 taps at 192 kHz, reads Foley's noise
      # about half a decibel lower.
      Array.new(SIZE) { tap(it - REACH + 1 - place) }
    end

    def self.tap(distance)
      angle = Math::PI * distance
      sinc(angle) * (Math.cos(angle / SIZE) ** 2)
    end

    def self.sinc(angle) = Math.sin(angle) / angle

    def self.places(steps) = Array.new(steps - 1) { Place.new(taps((it + 1).fdiv(steps))) }

    attr_reader :places

    def initialize(rate) = @places = Interpolation.places((RATE / rate).ceil)

    def spread = @spread ||= [1.0, *places.map(&:spread)].max
  end

  private_constant :Interpolation
end
