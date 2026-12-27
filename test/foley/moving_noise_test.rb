# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# The instruments that filter noise, each through a filter that moves. A
# filter that's asked to be where it is anyway leaves the sound as it was.
class MovingNoiseTest < Minitest::Test
  RATE = 8000
  BAND = Foley::Filter.new(:bandpass, 900.0, 1.4)
  SOUNDS = {
    burst: -> (band) { Foley::Burst.new(filter: band, attack: 0.002, fall: 0.01, length: 0.02) },
    slide: -> (band) { Foley::Slide.new(band:, sheen: band, grain: band, shimmer: 0.12, roughness: 6.0, length: 0.02) },
    swish: -> (band) { Foley::Swish.new(band:, span: 800.0, curve: 1.3, length: 0.02) },
    scrape: -> (band) { Foley::Scrape.new(band:, span: 800.0, every: 16, length: 0.02) },
  }.freeze

  def setup = @take = Foley::Take.new(rate: RATE, seed: 6)

  SOUNDS.each do |name, sound|
    define_method(:"test_a_#{name}_sounds_the_same_through_a_moving_filter_that_stays_where_it_is") do
      assert_equal levels(sound.call(BAND)), levels(sound.call(moving))
    end

    %i[pitch q].each do |setting|
      define_method(:"test_a_#{name}_moves_with_the_#{setting}_of_its_filter") do
        still, moved = [BAND, moving.with(**rising(setting))].map { levels(sound.call(it)) }

        assert_equal still.first, moved.first
        refute_in_delta still.last(80).sum(&:abs), moved.last(80).sum(&:abs), 0.001
      end
    end

    define_method(:"test_a_#{name}_asks_its_filter_every_5_milliseconds") do
      pitch, q = [900.0, 1.4].map { |number| Knob.new { number } }
      levels(sound.call(BAND.with(pitch:, q:)))

      assert_equal [[0.0, 0.005, 0.01, 0.015, 0.02]] * 2, [pitch.asked.uniq, q.asked.uniq]
    end
  end

  # BAND, with settings that could move, and don't.
  private def moving = BAND.with(pitch: Knob.new { 900.0 }, q: Knob.new { 1.4 })

  # The setting +name+ of BAND, doubling every hundredth of a second.
  private def rising(name) = { name => Knob.new { |time| BAND.public_send(name) * (2 ** (100 * time)) } }

  private def levels(sound) = sound.voice(@take).levels
end
