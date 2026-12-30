# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# How far sounds are from the notes they should be, in cents.
class CentsTest < Minitest::Test
  RATE = 8000
  OVERTONE = Foley::Partial.new(2.0, 0.35)
  BELL = [[1.0, 1.0], [2.0, 0.6], [2.76, 0.45], [5.4, 0.25]].map { Foley::Partial.new(*it) }

  # Instruments, each playing a note of so many hertz.
  NOTES = {
    tone: -> (pitch) { Foley::Tone.new(wave: :triangle, from: pitch, to: pitch, length: 0.5, attack: 0.01) },
    bass: -> (pitch) { Foley::Bass.new(pitch:, overtone: OVERTONE, attack: 0.01, decay: 2.2, release: 0.03, length: 0.45) },
    pluck: -> (pitch) { Foley::Pluck.new(pitch:, overtone: Foley::Partial.new(3.0, 0.25), decay: 7.0, attack: 0.004, length: 0.6) },
    bell: -> (pitch) { Foley::Bell.new(pitch:, partials: BELL, ring: 1.4, damping: 1.0, attack: 0.002, length: 1.0) },
    twang: -> (pitch) { Foley::Twang.new(pitch:, bright: 0.9, place: 0.2, ring: 1.5, length: 1.0) },
    loud_overtone: -> (pitch) { Foley::Bass.new(pitch:, overtone: OVERTONE.with(level: 3.0), attack: 0.01, decay: 2.2, release: 0.03, length: 0.45) },
  }.freeze

  # Sounds that nobody could sing: noise, drums, a slide, and a chord.
  UNPITCHED = {
    air: Foley::Air.new(length: 0.5),
    hat: Foley::Hat.new(decay: 70.0, length: 0.06),
    snare: Foley::Hit.new(noise: 0.8, pitch: 190.0, tone: 0.5, decay: 18.0, length: 0.22),
    kick: Foley::Kick.new(pitch: 48.0, sweep: 110.0, snap: 28.0, decay: 9.0, length: 0.35),
    slide: Foley::Tone.new(wave: :sine, from: 400.0, to: 800.0, length: 0.3, attack: 0.01),
    chord: Foley::Pad.new(pitches: [220.0, 277.2, 329.6], detune: 1.003, chorus: 0.3, attack: 0.1, release: 0.1, length: 0.5),
    silence: Foley::Clip.new([0.0] * 800),
    nothing: Foley::Clip.new([]),
  }.freeze

  # A note whose pitch wavers by 40 cents, five times a second.
  Singer = Data.define(:pitch, :length) do
    include Foley::Timed

    def level(time) = Math.sin((2 * Math::PI * pitch * time) + (2 * Math.sin(2 * Math::PI * 5 * time)))
  end

  NOTES.each do |name, note|
    define_method(:"test_a_#{name}_in_tune_is_out_by_nothing") { assert_in_delta 0.0, cents(note.(110.0), from: 110.0), 1.0 }

    define_method(:"test_a_#{name}_out_of_tune_is_out_by_that_much") { assert_in_delta(-31.0, cents(note.(440.0 * (2 ** (-31 / 1200.0))), from: 440.0), 1.0) }
  end

  UNPITCHED.each { |name, sound| define_method(:"test_#{name}_isnt_out_of_tune_or_in_it") { assert_nil cents(sound, from: 220.0) } }

  def test_a_note_far_from_what_it_should_be_is_out_by_all_of_it = { 1320.0 => 1901.96, 110.0 => -2400.0 }.each { |pitch, out| assert_in_delta out, cents(NOTES[:pluck].(pitch), from: 440.0), 1.0 }

  def test_a_note_that_wavers_is_out_by_its_middle = assert_in_delta 0.0, cents(Singer.new(pitch: 440.0, length: 1.0), from: 440.0), 1.0

  def test_a_stretch_of_a_tune_is_one_note_of_it
    tune = NOTES[:pluck].(440.0).followed_by(NOTES[:pluck].(660.0))

    assert_nil cents(tune, from: 440.0)
    assert_in_delta 0.0, cents(tune, from: 440.0, during: ..0.6), 1.0
    assert_in_delta 0.0, cents(tune, from: 660.0, during: 0.6..), 1.0
  end

  def test_the_rate_makes_no_difference = [11_025, 16_000].each { |rate| assert_in_delta(-31.0, cents(NOTES[:bell].(1000.0 * (2 ** (-31 / 1200.0))), from: 1000.0, rate:), 1.0, rate) }

  def test_a_note_that_isnt_a_number_is_an_error
    error = assert_raises(TypeError) { cents(NOTES[:tone].(440.0), from: "A4") }

    assert_equal 'from takes a number of hertz, not "A4"', error.message
  end

  private def cents(sound, from:, rate: RATE, **) = Foley.cents(Foley::Clip.record(sound, Foley::Take.new(rate:, seed: 1)), from:, rate:, **)
end
