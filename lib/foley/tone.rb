# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Tone < Measured.define(:wave, :from, :to, :length, :attack, but: [:wave])
    include Sound

    SHAPES = {
      sine: -> (phase) { Math.sin(2 * Math::PI * phase) },
      triangle: -> (phase) { 1 - (4 * (phase - 0.5).abs) },
      square: -> (phase) { (phase < 0.5) ? 0.6 : -0.6 },
    }.freeze

    WAVES = [*SHAPES.keys, :noise].freeze
    private_constant :WAVES

    def initialize(**)
      super
      Choice.check("a tone's wave", wave, WAVES)
    end

    def voice(take)
      size = take.floor(length)
      Voice.new(size:, level: Player.new(source(take, size), envelope(take, size)))
    end

    private def source(take, size) = noise? ? WhiteNoise.new(self, take) : oscillator(take.rate, size)

    private def noise? = wave == :noise

    private def oscillator(rate, size) = Oscillator.new(SHAPES.fetch(wave), Glide.new(self, rate, size))

    private def envelope(take, size) = Envelope.new((attack * take.rate).to_f, size)
  end
end

%w[player glide oscillator envelope].each { require_relative "tone/#{it}" }
