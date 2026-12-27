# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# A mix that stops dead 0.7 seconds in, while a steady drone and its echoes
# still sound, at 1000 samples a second.
class DeskStopTest < Minitest::Test
  ROOM = Foley::Room.new(feedback: 0.72, damping: 0.45, spread: 23, tail: 0.25, level: 0.16)
  DRONE = Foley::Clip.new([0.5] * 1000)

  def setup = @take = Foley::Take.new(rate: 1000, seed: 1)

  def test_a_mix_that_stops_is_silent_from_then_to_its_end_echoes_included
    going_on = record(drone)

    assert_equal(going_on.map { it.first(700) + ([0.0] * 300) }, record(drone.with(stop: 0.7)))
    refute_equal 0.5, going_on.first[699]
  end

  def test_nothing_past_the_stop_is_rendered
    ramp = Ramp.new(size: 10)
    record(Foley::Desk.new(seconds: 1.0, stop: 0.7).play(:drone, ramp, at: 0.697).play(:drone, ramp, at: 0.8))

    assert_equal [0, 1, 2], ramp.asked
  end

  def test_a_stop_past_the_end_changes_nothing = assert_equal record(drone), record(drone.with(stop: 1.5))

  def test_a_strip_alone_stops_when_the_mix_does = assert_equal record(drone.with(stop: 0.7)), record(drone.with(stop: 0.7).play(:hit, DRONE, at: 0.2).only(:drone))

  private def drone = Foley::Desk.new(seconds: 1.0, room: ROOM).play(:drone, DRONE, at: 0.0)

  private def record(desk) = desk.record(@take).map(&:levels)
end
