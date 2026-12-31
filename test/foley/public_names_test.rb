# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "foley"

class PublicNamesTest < Minitest::Test
  MIXING = %i[Clip Desk Filter Follower Level Master Play Room Strip Take Wave].freeze

  INSTRUMENTS = %i[Air Bass Bell Burst Crash Hat Hit Horn Kick Metal Mouth Pad Partial Pluck Puff Resonance Scrape Shake Slide Swish Thump Tone Twang].freeze

  PARTS = %i[Allpass Biquad Comb Curve Delay Gains Hiss Noisy Reverberator Ringer Sound Timed Voice WhiteNoise].freeze

  def test_the_classes_and_modules_of_foley_are_private_but_these = assert_equal [*MIXING, *INSTRUMENTS, *PARTS].sort, Foley.constants.sort

  def test_their_constants_are_private_but_these = assert_equal({ Curve: [:TURN], Room: [:ALLPASSES, :COMBS], Tone: [:SHAPES] }, constants_of_each)

  private def constants_of_each = Foley.constants.sort.to_h { [it, Foley.const_get(it).constants.sort] }.reject { |_, constants| constants.empty? }
end
