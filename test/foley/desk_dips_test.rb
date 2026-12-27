# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# A desk whose bass dips under its kick. The bass is a steady level of 1, so
# that each of its samples is the gain there, at 1000 samples a second.
class DeskDipsTest < Minitest::Test
  BASS = Foley::Clip.new([1.0] * 1000)
  KICK = Foley::Clip.new([0.5, -0.5])

  def test_a_strip_falls_by_its_dip_when_the_other_strikes_and_comes_back = assert_equal [1.0, 0.4, 0.7, 1.0], bass(struck(0.5)).values_at(495, 500, 625, 750)

  def test_a_strip_falls_over_the_5_milliseconds_before_a_strike = assert_equal [1.0, 0.88, 0.76, 0.64, 0.52, 0.4], bass(struck(0.5)).slice(495..500).map { it.round(12) }

  def test_a_strip_takes_as_long_to_come_back_as_it_is_told = assert_equal [0.4, 0.7, 1.0], bass(struck(0.5).strip(:bass, recovery: 0.1)).values_at(500, 550, 600)

  def test_a_strip_told_to_come_back_at_once_does = assert_equal [0.52, 1.0], bass(struck(0.5).strip(:bass, recovery: 0.0)).values_at(499, 500).map { it.round(12) }

  def test_each_strike_dips_to_the_same_depth_however_close_the_last = assert_equal [0.4, 0.4, 0.4], bass(struck(0.5, 0.501, 0.502)).slice(500..502)

  def test_a_strike_before_the_mix_begins_is_still_coming_back_when_it_does = assert_equal [0.64, 1.0], bass(struck(-0.1)).values_at(0, 999).map { it.round(12) }

  def test_a_strike_at_either_end_of_the_mix_dips_only_there
    assert_equal [0.4, 1.0], bass(struck(0.0)).values_at(0, 999)
    assert_equal [1.0, 0.4], bass(struck(0.999)).values_at(0, 999)
  end

  def test_a_strip_dips_by_nothing_unless_told = assert_equal BASS.levels, bass(desk.strip(:bass, under: :kick).play(:kick, KICK, at: 0.5))

  def test_a_strip_under_one_that_never_strikes_doesnt_dip = assert_equal BASS.levels, bass(desk.strip(:bass, dips: 0.6, under: :kick).strip(:kick))

  def test_a_dip_comes_after_the_filter
    filter = Foley::Filter.new(:highpass, 100.0, 0.707)

    assert_in_delta 0.4 * filter.apply(BASS, take).levels[10], bass(struck(0.01).strip(:bass, filter:))[10]
  end

  def test_a_strip_alone_dips_as_it_does_in_the_mix
    whole = struck(0.2, 0.5).strip(:bass, gain: 0.8).play(:hats, KICK, at: 0.4)
    apart = %i[bass kick hats].map { whole.only(it).record(take).first.levels }

    whole.record(take).first.levels.zip(apart.transpose) { |level, parts| assert_in_delta level, parts.sum, 1e-12 }
  end

  def test_only_keeps_when_a_strip_it_leaves_out_strikes = assert_equal [[0.2, 0.5], [0.2, 0.5], []], [struck(0.5, 0.2), struck(0.5, 0.2).only(:bass).only(:bass), struck(0.5, 0.2).only(:kick).only(:kick)].zip(%i[kick kick bass]).map { |mix, name| mix.strikes(name) }

  def test_a_strip_alone_is_the_same_in_two_mixes_unless_what_it_sounds_like_changed
    before, louder, moved = [struck(0.2, 0.5), struck(0.5, 0.2).strip(:kick, gain: 2.0), struck(0.2, 0.6)].map { it.only(:bass) }

    assert_equal before, louder
    refute_equal before, moved
  end

  private def desk = Foley::Desk.new(seconds: 1.0).play(:bass, BASS, at: 0.0)

  # The desk, with its bass dipping by 0.6 under a kick at each of +times+.
  private def struck(*times) = times.reduce(desk.strip(:bass, dips: 0.6, under: :kick)) { |mix, at| mix.play(:kick, KICK, at:) }

  private def bass(desk) = desk.only(:bass).record(take).first.levels

  private def take = Foley::Take.new(rate: 1000, seed: 1)
end
