# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# Strips that dip under nothing on their desk: a misspelled strip, or none.
class DeskUnderTest < Minitest::Test
  def test_recording_raises_when_a_strip_dips_under_one_the_desk_doesnt_have
    error = assert_raises(KeyError) { record(misspelled) }

    assert_equal "strip :bass dips under :kik, a strip that the desk doesn't have", error.message
  end

  def test_the_error_has_what_ruby_needs_to_suggest_the_right_name
    error = assert_raises(KeyError) { record(misspelled) }

    assert_equal [:kik, %i[bass kick]], [error.key, error.receiver.keys]
  end

  def test_a_strip_alone_raises_for_a_misspelled_strip_as_the_mix_does = assert_raises(KeyError) { record(misspelled.only(:bass).only(:bass)) }

  def test_recording_raises_when_a_strip_is_told_how_far_to_dip_and_not_under_what
    error = assert_raises(ArgumentError) { record(desk.strip(:bass, dips: 0.6)) }

    assert_equal "strip :bass has dips: but no under:, the name of the strip that it dips under", error.message
  end

  def test_it_raises_before_anything_is_rendered
    ramp = Ramp.new(size: 3)
    assert_raises(KeyError) { record(misspelled.play(:a, ramp, at: 0.0)) }

    assert_empty ramp.asked
  end

  # The desk, with its bass dipping under a strip that isn't on it.
  private def misspelled = desk.strip(:bass, dips: 0.6, under: :kik)

  private def desk = Foley::Desk.new(seconds: 0.002).strip(:bass).play(:kick, Foley::Clip.new([1.0]), at: 0.0)

  private def record(desk) = desk.record(Foley::Take.new(rate: 1000, seed: 1)).first.levels
end
