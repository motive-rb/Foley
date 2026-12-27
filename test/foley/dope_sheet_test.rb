# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"
require "dope_sheet"

# DopeSheet's parts, as settings that move. Each part here rises from 0 to 1
# over a tenth of a second, from 0.1 on. The sound is a steady level of 1, so
# that each sample is the gain there, at 1000 samples a second.
class DopeSheetTest < Minitest::Test
  PARTS = {
    tween: DopeSheet::Tween.new(from: 0.0, to: 1.0, start: 0.1, duration: 0.1),
    dial: DopeSheet::Dial.steady(0.0).turn(1.0, at: 0.1, over: 0.1),
    channel_of_a_track: DopeSheet::Track.new.key(0.0, level: 0.0).move(0.1, over: 0.1, level: 1.0)[:level],
    fade: DopeSheet::Fade.new(start: 0.1, fade_in: 0.1),
  }.freeze
  STEADY = Foley::Clip.new([1.0] * 300)

  PARTS.each do |name, part|
    define_method(:"test_a_#{name}_moves_a_gain_and_lands_when_the_picture_does") do
      levels = Foley::Desk.new(seconds: 0.3).play(:hum, STEADY, at: 0.0, gain: part).record(Foley::Take.new(rate: 1000, seed: 1)).first.levels

      { 0 => 0.0, 100 => 0.0, 125 => 0.25, 150 => 0.5, 199 => 0.99, 200 => 1.0, 299 => 1.0 }.each { |sample, level| assert_in_delta level, levels[sample], 1e-9 }
    end
  end

  def test_a_tween_opens_a_filter = assert_equal Foley::Filter.new(:lowpass, 2250.0, 0.7), Foley::Filter.new(:lowpass, DopeSheet::Tween.new(from: 300.0, to: 4200.0, duration: 1.2), 0.7).at(0.6)
end
