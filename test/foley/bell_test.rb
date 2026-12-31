# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"

class BellTest < Minitest::Test
  def test_a_partial_falls_to_1_over_e_in_its_ring_over_its_damping_plus_its_ratio = assert_in_delta 1 / Math::E, share_left(ratio: 2.5, ring: 0.3, damping: 0.5, after: 0.1)

  def test_a_partial_at_a_ratio_of_1_without_damping_falls_to_1_over_e_in_its_ring = assert_in_delta 1 / Math::E, share_left(ratio: 1.0, ring: 0.1, damping: 0.0, after: 0.1)

  # How much of a partial at 1000 Hz is left `after` that many seconds: a whole
  # number of its turns, so that only the fall sets the two levels apart.
  private def share_left(ratio:, after:, **fall)
    bell = Foley::Bell.new(pitch: 1000 / ratio, partials: [Foley::Partial.new(ratio, 1.0)], attack: 0.0, length: 0.5, **fall)
    levels = Foley::Clip.record(bell, Foley::Take.new(rate: 48_000, seed: 1)).levels
    crest = 12
    levels.fetch(crest + (after * 48_000).round) / levels.fetch(crest)
  end
end
