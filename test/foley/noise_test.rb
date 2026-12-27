# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class NoiseTest < Minitest::Test
  HAT = Foley::Hat.new(decay: 70, length: 0.06)

  def setup = @take = Foley::Take.new(rate: 1000, seed: 42)

  def test_what_plays_before_a_sound_leaves_its_noise_alone = assert_equal after(HAT.with(length: 0.01)), after(HAT.with(length: 0.02))

  def test_a_sound_played_twice_is_the_same_twice = assert_equal levels(HAT), levels(HAT)

  def test_a_changed_setting_keeps_the_sounds_noise = assert_equal levels(HAT), levels(HAT.with(length: 0.08)).first(60)

  def test_each_kind_of_sound_draws_noise_of_its_own = refute_equal @take.stream(HAT).rand, @take.stream(Foley::Crash.new(decay: 1.8, attack: 0.003, release: 1.0, length: 4.0)).rand

  def test_each_variation_gives_other_noise = assert_equal 4, [0, 1, 2, -1].map { levels(HAT, @take.varied(it)) }.uniq.size

  def test_a_variation_is_the_same_each_time = assert_equal levels(HAT, @take.varied(3)), levels(HAT, @take.varied(3))

  def test_variation_0_is_the_sound_unvaried = assert_equal levels(HAT), levels(HAT, @take.varied(0))

  def test_variations_of_a_variation_differ_from_it = refute_equal levels(HAT, @take.varied(1)), levels(HAT, @take.varied(1).varied(1))

  def test_a_sounds_noise_leaves_the_callers_random_numbers_alone = assert_equal Random.new(42).rand, @take.tap { levels(HAT) }.random.rand

  def test_a_seed_gives_the_same_noise_in_every_release = assert_equal [0.6423155726325946, 0.17924843686601555], [@take, @take.varied(3)].map { it.stream(HAT).rand }

  private def levels(sound, take = @take) = sound.voice(take).levels

  # A hat's levels, after +sound+ is rendered in the same take.
  private def after(sound) = levels(sound).then { levels(HAT) }
end
