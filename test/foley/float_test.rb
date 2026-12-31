# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# Where Foley takes a number that isn't a count, it takes a whole one too, and
# every value answers a Float.
class FloatTest < Minitest::Test
  Fader = Foley.const_get(:Fader)
  Delayed = Foley.const_get(:Delayed)

  TONE = Foley::Tone.new(wave: :sine, from: 2.0, to: 2.0, length: 1.0, attack: 0.0)
  BAND = Foley::Filter.new(:lowpass, 400.0, 0.7)
  PARTIAL = Foley::Partial.new(2.0, 1.0)

  # Each value, made with +n+, which turns a whole number into what it's given.
  VALUES = [
    -> (n) { Foley::Air.new(length: n.(1)) },
    -> (n) { Foley::Bass.new(pitch: n.(2), overtone: PARTIAL, attack: n.(1), decay: n.(1), release: n.(1), length: n.(1)) },
    -> (n) { Foley::Bell.new(pitch: n.(2), partials: [PARTIAL], ring: n.(1), damping: n.(1), attack: n.(1), length: n.(1)) },
    -> (n) { Foley::Burst.new(filter: BAND, attack: n.(1), fall: n.(1), length: n.(1)) },
    -> (n) { Foley::Puff.new(filter: BAND, attack: n.(1), fall: n.(1), length: n.(1)) },
    -> (n) { Foley::Clip.new([n.(1), n.(0)]) },
    -> (n) { Foley::Crash.new(decay: n.(1), attack: n.(1), release: n.(1), length: n.(1)) },
    -> (n) { Foley::Desk.new(seconds: n.(2), stop: n.(1)) },
    -> (n) { Fader.new(gain: n.(2), pan: n.(1)) },
    -> (n) { Foley::Filter.new(:lowpass, n.(400), n.(1)) },
    -> (n) { Foley::Gains.new([n.(1)], [n.(0)]) },
    -> (n) { Foley::Hat.new(decay: n.(1), length: n.(1)) },
    -> (n) { Foley::Hit.new(noise: n.(1), pitch: n.(2), tone: n.(1), decay: n.(1), length: n.(1)) },
    -> (n) { Foley::Horn.new(pitch: n.(2), harmonics: [n.(1)], breath: n.(1), attack: n.(1), release: n.(1), length: n.(1), cents: n.(10), human: n.(1)) },
    -> (n) { Foley::Kick.new(pitch: n.(2), sweep: n.(1), snap: n.(1), decay: n.(1), length: n.(1)) },
    -> (n) { Foley::Master.new(fade_in: n.(1), fade_out: n.(1), drive: n.(1)) },
    -> (n) { Foley::Metal.new(pitch: n.(2), partials: [PARTIAL], ring: n.(1), beat: n.(1), spread: n.(1), attack: n.(1), length: n.(1)) },
    -> (n) { Foley::Mouth.new(pitch: { n.(0) => n.(2) }, vowel: { n.(0) => :ah }, size: n.(1), rough: n.(1), attack: n.(1), release: n.(1), length: n.(1), human: n.(2)) },
    -> (n) { Foley::Pad.new(pitches: [n.(2)], detune: n.(1), chorus: n.(1), attack: n.(1), release: n.(1), length: n.(1)) },
    -> (n) { Foley::Partial.new(n.(2), n.(1)) },
    -> (n) { Foley::Desk.new(seconds: 1.0).play(:pad, TONE, at: n.(1), gain: n.(2), pan: n.(1)).plays.first },
    -> (n) { Foley::Pluck.new(pitch: n.(2), overtone: PARTIAL, decay: n.(1), attack: n.(1), length: n.(1)) },
    -> (n) { Foley::Resonance.new(n.(100), n.(1), n.(12)) },
    -> (n) { Foley::Ringer.new(n.(2), n.(1), n.(1), n.(1)) },
    -> (n) { Foley::Room.new(feedback: n.(0), damping: n.(0), spread: 1, tail: n.(1), level: n.(1)) },
    -> (n) { Foley::Scrape.new(band: BAND, span: n.(100), every: 16, length: n.(1)) },
    -> (n) { Foley::Shake.new(width: n.(20), speed: n.(6), after: n.(1)) },
    -> (n) { Foley::Slide.new(band: BAND, sheen: BAND, grain: BAND, shimmer: n.(1), roughness: n.(1), length: n.(1)) },
    -> (n) { Foley::Desk.new(seconds: 1.0).strip(:pad, gain: n.(2), share: n.(1), dips: n.(1), recovery: n.(1)).strips.fetch(:pad) },
    -> (n) { Foley::Swish.new(band: BAND, span: n.(100), curve: n.(1), length: n.(1)) },
    -> (n) { Foley::Thump.new(pitch: n.(2), drop: n.(1), glide: n.(1), fall: n.(1), attack: n.(1), length: n.(1)) },
    -> (n) { Foley::Tone.new(wave: :sine, from: n.(2), to: n.(2), length: n.(1), attack: n.(1)) },
    -> (n) { Foley::Twang.new(pitch: n.(2), bright: n.(1), place: n.(1), ring: n.(1), length: n.(1)) },
    -> (n) { TONE.delayed(n.(1)) },
    -> (n) { TONE.shaped(n.(1)) },
    -> (n) { TONE.landing(n.(1)) },
  ].freeze

  def test_a_value_made_with_whole_numbers_is_the_one_made_with_floats = VALUES.each { assert_same_value(it.(:itself.to_proc), it.(:to_f.to_proc)) }

  def test_what_counts_stays_whole = assert_equal [1, 16], [Foley::Room.new(feedback: 0, damping: 0, spread: 1, tail: 0, level: 0).spread, Foley::Scrape.new(band: BAND, span: 1, every: 16, length: 1).every]

  def test_a_setting_that_moves_is_asked_for_a_float_and_answered_as_one
    asked = Knob.new { 2 }
    fader = Fader.new(gain: asked).at(1)

    assert_equal ["2.0", "[1.0]"], [fader.gain.to_s, asked.asked.to_s]
  end

  def test_a_voice_and_a_delay_answer_floats
    voice = Foley::Voice.new(size: 2, level: -> (_index) { 1 })
    delay = Foley::Delay.new(1).tap { it.write(1) }

    assert_equal "[[1.0, 1.0], 1.0, 1.0]", [voice.levels, voice.at(0), delay.read].to_s
    assert_equal "[1.0]", Foley::Clip.new([0.5]).map(-> (*) { 1 }).levels.to_s
    assert_equal "1.0", Foley::Air.new(length: 1.0).level(0, 1).to_s
  end

  def test_the_shapes_of_whole_numbers_are_those_of_floats
    curve = Foley::Curve

    assert_equal [curve.rise(1.0, 2.0), curve.fall(1.0, 2.0), curve.release(1.0, 2.0, 4.0)], [curve.rise(1, 2), curve.fall(1, 2), curve.release(1, 2, 4)]
  end

  private def assert_same_value(whole, float)
    assert_equal 1, { whole => 1, float => 2 }.size, float.inspect
    assert_equal float.to_h.to_s, whole.to_h.to_s
  end
end
