# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# A desk whose strips echo in a room. The rate is low enough for the room's
# first echo, 557 samples on, to come within the mix.
class DeskRoomTest < Minitest::Test
  Fader = Foley.const_get(:Fader)
  ROOM = Foley::Room.new(feedback: 0.72, damping: 0.45, spread: 23, tail: 0.25, level: 0.16)
  THUD = Foley::Clip.new([1.0, 0.5, -0.25])

  def setup = @take = Foley::Take.new(rate: 1000, seed: 1)

  def test_everything_on_the_desk_echoes_in_its_room = assert_equal mixed(THUD.levels, echoes(THUD)), record(desk.play(:door, THUD, at: 0.0))

  def test_a_strip_sends_only_its_share_to_the_room = assert_equal mixed(THUD.levels, echoes(THUD.scaled(0.25))), record(desk.strip(:door, share: 0.25).play(:door, THUD, at: 0.0))

  def test_a_strip_with_a_share_of_0_has_no_echoes = assert_equal [silence(THUD.levels)] * 2, record(desk.strip(:door, share: 0.0).play(:door, THUD, at: 0.0))

  def test_a_strips_echoes_turn_down_with_it = assert_equal mixed(THUD.scaled(0.5).levels, echoes(THUD.scaled(0.5))), record(desk.strip(:door, gain: 0.5).play(:door, THUD, at: 0.0))

  def test_whole_numbers_echo_as_decimals_do = assert_equal record(desk.play(:door, THUD, at: 0.0)), record(desk.strip(:door, gain: 1, share: 1).play(:door, THUD, at: 0.0))

  def test_the_room_hears_the_middle_of_a_panned_sound
    left, right = Fader.new(pan: 0.5).stereo
    expected = echoes(THUD.scaled((left + right) / 2)).first
    dry = record(Foley::Desk.new(seconds: 1.0).play(:door, THUD, at: 0.0, pan: 0.5)).first

    record(desk.play(:door, THUD, at: 0.0, pan: 0.5)).first.zip(dry, expected) { |level, sound, echo| assert_in_delta sound + echo, level, 1e-12 }
  end

  def test_the_strips_recorded_apart_add_up_to_the_whole_echoes_included
    whole = desk.strip(:door, share: 0.5).play(:door, THUD, at: 0.0).play(:key, THUD, at: 0.1, pan: -0.8)
    apart = %i[door key].map { record(whole.only(it)).flatten }

    record(whole).flatten.zip(apart.transpose) { |level, parts| assert_in_delta level, parts.sum, 1e-12 }
  end

  private def desk = Foley::Desk.new(seconds: 1.0, room: ROOM)

  private def record(desk) = desk.record(@take).map(&:levels)

  # +levels+, then silence to the end of the mix.
  private def silence(levels) = levels + Array.new(1000 - levels.size, 0.0)

  # The room's answer to +clip+, left and right, as long as the mix.
  private def echoes(clip) = ROOM.apply(Foley::Clip.new(silence(clip.levels)), @take).map { it.levels.first(1000) }

  # +levels+ in the middle, with +echoes+ on each side.
  private def mixed(levels, echoes) = echoes.map { |side| silence(levels).zip(side).map(&:sum) }
end
