# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Spectrum
    LOWEST = 20.0
    SEMITONE = 2 ** (1 / 12.0) #: Float

    def self.size(rate) = 1 << Math.log2(rate).ceil

    def self.powers(frames, fourier) = frames.map { fourier.powers(it) }.transpose.map(&:sum)

    def initialize(levels, rate)
      size = Spectrum.size(rate)
      @powers = Spectrum.powers(levels.each_slice(size).to_a, Fourier.new(size / 2))
      @step = rate.fdiv(size)
    end

    def audible = band(above(LOWEST), @powers.size)

    def near(pitch) = band(above(pitch / SEMITONE), below(pitch * SEMITONE))

    def center(pitch) = 2.times.reduce(pitch) { |middle, _| near(middle).mean }

    private def above(pitch) = (pitch / @step).ceil

    private def below(pitch) = (pitch / @step).floor

    private def band(first, last) = Band.new(@powers[first..last].to_a, first, @step)
  end

  private_constant :Spectrum
end
