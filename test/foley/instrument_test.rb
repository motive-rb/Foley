# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# Instruments that someone else writes, which know nothing of Foley: a length
# and a level at each time, at 1000 samples a second.
class InstrumentTest < Minitest::Test
  Trumpet = Data.define(:pitch, :length) do
    def level(time) = Math.sin(time * pitch * 2 * Math::PI) * Math.exp(-3 * time)
  end

  # An instrument with noise, the kind of which is all it has of Foley's.
  Shaker = Data.define(:decay, :length) do
    def level(time, drawn) = drawn * Math.exp(-decay * time)

    def source = Foley::Hiss
  end

  # A sound that makes its voice by itself, and has none of Sound's methods.
  Click = Data.define(:length, :level) do
    def voice(take) = Foley::Voice.new(size: take.round(length), level: -> (_) { 0.5 })
  end

  # An instrument with Sound's methods, and without a voice.
  Horn = Data.define(:length) do
    include Foley::Sound

    def level(time) = time
  end

  TRUMPET = Trumpet.new(pitch: 100.0, length: 0.0046)
  SHAKER = Shaker.new(decay: 70.0, length: 0.004)
  CLICK = Click.new(length: 0.002, level: 3)
  KNOCK = Foley::Clip.new([1.0, 0.5])

  def setup = @take = Foley::Take.new(rate: 1000, seed: 6)

  def test_an_instruments_level_at_a_sample_is_its_level_at_that_time = assert_equal [0.0, 0.001, 0.002, 0.003, 0.004].map { TRUMPET.level(it) }, levels(TRUMPET)

  def test_a_desk_plays_an_instrument
    left, right = Foley::Desk.new(seconds: 0.008).play(:tune, TRUMPET, at: 0.002, gain: 0.5).record(@take).map(&:levels)

    assert_equal [0.0, 0.0, *levels(TRUMPET).map { it * 0.5 }, 0.0], left
    assert_equal left, right
  end

  def test_a_sound_goes_over_an_instrument_and_before_one
    assert_equal [1.0, 0.5 + TRUMPET.level(0.001), *levels(TRUMPET).drop(2)], levels(KNOCK.over(TRUMPET))
    assert_equal [1.0, 0.5, *levels(TRUMPET)], levels(KNOCK.followed_by(TRUMPET))
  end

  def test_an_instrument_draws_the_noise_that_one_of_foleys_would
    hiss = Foley::Hiss.new(SHAKER, @take)

    assert_equal [0.0, 0.001, 0.002, 0.003].map { SHAKER.level(it, hiss.next) }, levels(SHAKER)
  end

  def test_the_seed_and_the_variation_choose_an_instruments_noise
    varied = Foley::Desk.new(seconds: 0.004).play(:shakers, SHAKER, at: 0.0, variation: 2).record(@take).first.levels

    assert_equal levels(SHAKER, @take.varied(2)), varied
    refute_equal levels(SHAKER), varied
    refute_equal levels(SHAKER), levels(SHAKER, Foley::Take.new(rate: 1000, seed: 7))
  end

  def test_a_sound_of_an_instrument_has_the_methods_of_sound
    trumpet = Foley::Sound.of(TRUMPET)

    assert_kind_of Foley::Sound, trumpet
    assert_equal levels(TRUMPET).map { it * 0.5 }, levels(trumpet.shaped(0.5))
    assert_equal levels(TRUMPET).reverse, levels(trumpet.backward)
    assert_equal levels(SHAKER, @take.varied(1)), levels(Foley::Sound.of(SHAKER).varied(1))
  end

  def test_sounds_of_equal_instruments_are_equal
    assert_equal Foley::Sound.of(TRUMPET), Foley::Sound.of(TRUMPET.with(pitch: 100.0))
    refute_equal Foley::Sound.of(TRUMPET), Foley::Sound.of(TRUMPET.with(pitch: 200.0))
  end

  def test_a_play_keeps_the_instrument_it_was_given = assert_same TRUMPET, Foley::Desk.new(seconds: 1.0).play(:tune, TRUMPET, at: 0.0).plays.first.sound

  def test_a_sound_that_makes_its_voice_is_played_by_its_voice
    assert_equal [0.5, 0.5], levels(CLICK)
    assert_equal [0.25, 0.25], levels(Foley::Sound.of(CLICK).shaped(0.5))
  end

  def test_a_sound_of_a_sound_is_that_sound = [KNOCK, Foley::Sound.of(TRUMPET)].each { assert_same it, Foley::Sound.of(it) }

  def test_an_instrument_that_includes_sound_needs_no_voice = assert_equal [0.0, 0.001, 0.0, 0.001], levels(Horn.new(length: 0.002).followed_by(Horn.new(length: 0.002)))

  def test_an_instrument_of_no_length_is_silent = assert_empty levels(TRUMPET.with(length: 0))

  private def levels(sound, take = @take) = Foley::Clip.record(sound, take).levels
end
