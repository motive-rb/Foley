# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# A sound with an attack of 0 is at its loudest from its first sample, and a mix
# with a fade of 0 doesn't fade.
class NoAttackTest < Minitest::Test
  OVERTONE = Foley::Partial.new(2.0, 0.3)
  FILTER = Foley::Filter.new(:lowpass, 1000.0, 0.7)

  # An instrument of each class that has an attack, given the attack.
  INSTRUMENTS = {
    bass: -> (attack) { Foley::Bass.new(pitch: 100.0, overtone: OVERTONE, attack:, decay: 2.0, release: 0.1, length: 0.2) },
    bell: -> (attack) { Foley::Bell.new(pitch: 100.0, partials: [OVERTONE], ring: 1.0, damping: 1.0, attack:, length: 0.2) },
    burst: -> (attack) { Foley::Burst.new(filter: FILTER, attack:, fall: 0.1, length: 0.2) },
    puff: -> (attack) { Foley::Puff.new(filter: FILTER, attack:, fall: 0.1, length: 0.2) },
    crash: -> (attack) { Foley::Crash.new(decay: 2.0, attack:, release: 0.1, length: 0.2) },
    horn: -> (attack) { Foley::Horn.new(pitch: 100.0, harmonics: [1.0, 0.3], breath: 1.0, attack:, release: 0.1, length: 0.2) },
    metal: -> (attack) { Foley::Metal.new(pitch: 100.0, partials: [OVERTONE], ring: 1.0, beat: 2.0, spread: 0.5, attack:, length: 0.2) },
    mouth: -> (attack) { Foley::Mouth.new(pitch: 100.0, vowel: :ah, attack:, release: 0.1, length: 0.2) },
    pad: -> (attack) { Foley::Pad.new(pitches: [100.0], detune: 1.01, chorus: 0.3, attack:, release: 0.1, length: 0.2) },
    pluck: -> (attack) { Foley::Pluck.new(pitch: 100.0, overtone: OVERTONE, decay: 2.0, attack:, length: 0.2) },
    thump: -> (attack) { Foley::Thump.new(pitch: 100.0, drop: 0.5, glide: 0.1, fall: 0.2, attack:, length: 0.2) },
  }.freeze

  def setup = @take = Foley::Take.new(rate: 8000, seed: 1)

  # An attack shorter than one sample is over by the second.
  INSTRUMENTS.each do |name, instrument|
    define_method(:"test_a_#{name}_can_start_at_once") { assert_equal levels(instrument.(1e-9)).drop(1), levels(instrument.(0.0)).drop(1) }
  end

  def test_its_first_sample_is_as_loud_as_the_attack_leaves_it
    crash = INSTRUMENTS.fetch(:crash).(0.0)

    assert_equal Foley::Hiss.new(crash, @take).next, levels(crash).first
  end

  def test_a_mix_can_start_and_end_without_a_fade = [0, 0.0].each do |none|
    master = Foley::Master.new(fade_in: none, fade_out: none, drive: 1.0)

    assert_equal [Math.tanh(0.5)] * 3, Foley::Clip.new([0.5] * 3).mastered(master, @take).levels
  end

  private def levels(sound) = Foley::Clip.record(sound, @take).levels
end
