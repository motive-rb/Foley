# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# A pitch that falls in no time, or never does, is still a pitch, and a level
# that falls in no time is gone at once.
class ImmediateFallTest < Minitest::Test
  def setup = @take = Foley::Take.new(rate: 1000, seed: 1)

  def test_a_thump_with_a_glide_of_0_sounds = assert_empty(levels(thump(0.0)).reject(&:finite?))

  def test_a_thump_with_a_glide_of_0_is_at_the_end_of_its_fall_from_the_start = assert_equal(levels(thump(1.0, pitch: 50.0, drop: 0.0)), levels(thump(0.0)))

  def test_a_kick_with_a_snap_of_0_stays_where_its_sweep_starts = levels(kick(1e-9)).zip(levels(kick(0.0))) { |nearly, level| assert_in_delta nearly, level, 0.001 }

  def test_a_kick_with_an_infinite_snap_is_at_its_pitch_from_the_start = assert_equal(levels(kick(9.0, sweep: 0.0)), levels(kick(Float::INFINITY)))

  def test_a_fall_in_no_time_is_over_from_the_start = assert_equal([0.0] * 3, [0, 0.0, 1.0].map { Foley::Curve.fall(it, 0.0) })

  def test_a_decay_in_no_time_is_over_from_the_start = assert_equal([0.0] * 3, [0, 0.0, 1.0].map { Foley::Curve.decay(it, Float::INFINITY) })

  private def thump(glide, pitch: 100.0, drop: 0.5) = Foley::Thump.new(pitch:, drop:, glide:, fall: 0.2, attack: 0.002, length: 0.05)

  private def kick(snap, sweep: 110.0) = Foley::Kick.new(pitch: 48.0, sweep:, snap:, decay: 9.0, length: 0.05)

  private def levels(sound) = Foley::Clip.record(sound, @take).levels
end
