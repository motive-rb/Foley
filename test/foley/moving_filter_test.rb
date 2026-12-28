# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# Filters whose pitch and q move while a sound plays.
class MovingFilterTest < Minitest::Test
  Memory = Foley.const_get(:Memory)

  Filter = Foley::Filter
  RATE = 8000

  # A tenth of a second of noise.
  NOISE = Foley::Clip.new(Random.new(1).then { |random| Array.new(800) { (random.rand * 2) - 1 } })

  def setup = @take = Foley::Take.new(rate: RATE, seed: 1)

  def test_a_filter_moves_as_smoothly_as_if_it_were_set_anew_for_every_sample
    opening = Filter.new(:lowpass, Knob.new { 300.0 + (4000.0 * it) }, Knob.new { 0.7 + (5.0 * it) })

    opening.apply(NOISE, @take).levels.zip(set_anew(opening)) { |moved, expected| assert_in_delta expected, moved, 0.001 }
  end

  def test_a_moving_setting_that_stays_where_it_is_sounds_as_a_number_does
    still = Filter.new(:bandpass, 900.0, 1.4)

    assert_equal still.apply(NOISE, @take), still.with(pitch: Knob.new { 900.0 }, q: Knob.new { 1.4 }).apply(NOISE, @take)
  end

  def test_asks_a_setting_every_5_milliseconds_from_the_sounds_start_and_for_nothing_but_at
    pitch = Knob.new { 900.0 }
    Filter.new(:lowpass, pitch, 0.7).apply(Foley::Clip.new(NOISE.levels.first(100)), @take)

    assert_equal [0.0, 0.005, 0.01, 0.015], pitch.asked
  end

  def test_at_a_time_a_moving_filter_is_one_that_stays_there = assert_equal Filter.new(:lowpass, 250.0, 3.0), Filter.new(:lowpass, Knob.new { it * 500 }, Knob.new { it * 6 }).at(0.5)

  def test_a_filter_that_doesnt_move_is_the_same_at_any_time = assert_equal Filter.new(:lowpass, 250.0, 3.0), Filter.new(:lowpass, 250.0, 3.0).at(0.5)

  def test_a_strips_filter_moves_by_the_mixs_time_and_is_asked_once_for_both_sides
    pitch = Knob.new { 300.0 + (4000.0 * it) }
    desk = Foley::Desk.new(seconds: 0.1).strip(:hiss, filter: Filter.new(:lowpass, pitch, 0.7)).play(:hiss, NOISE, at: 0.05)
    late = Foley::Clip.new(Array.new(400, 0.0) + NOISE.levels.first(400))
    recorded = desk.record(@take)

    assert_equal pitch.asked.uniq, pitch.asked
    assert_equal [desk.strips[:hiss].filter.apply(late, @take)] * 2, recorded
  end

  # NOISE through +filter+, its gains worked out anew for each sample.
  private def set_anew(filter)
    memory = Memory.new
    NOISE.levels.each_with_index.map { |level, index| memory.keep(level, filter.at(@take.time(index)).gains(RATE).response(level, memory)) }
  end
end
