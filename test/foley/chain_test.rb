# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class ChainTest < Minitest::Test
  Chain = Foley.const_get(:Chain)

  CLIP = Foley::Clip.new([1.0, 0.5, -0.25])

  def test_makes_each_change_to_what_the_one_before_gave
    chain = Chain.new([-> (level, index) { level + index }, -> (level, _) { level * 2 }])

    assert_equal [2.0, 3.0, 3.5], CLIP.map(chain).levels
  end

  def test_filters_in_a_chain_run_as_they_do_one_by_one
    first, second = [100.0, 200.0].map { Foley::Filter.new(:lowpass, it, 0.7) }

    assert_equal CLIP.map(first.start(1000)).map(second.start(1000)), CLIP.map(Chain.start([first, second], 1000))
  end
end
