# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"
require "pp"

# An error about a recording shows what it is, and not every level in it.
class LongErrorTest < Minitest::Test
  CLIP = Foley::Clip.new([0.123456789] * 48_000)
  DESK = Foley::Desk.new(seconds: 1.0)

  # Each gives a recording, or two, where something else goes.
  MISTAKES = [
    -> { DESK.play(:bed, [CLIP, CLIP], at: 0.0) },
    -> { Foley::Clip.record([CLIP, CLIP], Foley::Take.new(rate: 48_000, seed: 1)) },
    -> { DESK.strip(:bed, gain: CLIP) },
    -> { DESK.strip(:bed, filter: CLIP.following(over: 0.1, rate: 48_000)) },
    -> { DESK.strip(:bed, filter: Foley::Level.of([CLIP], rate: 48_000).tap(&:loudness).tap(&:peak)) },
  ].freeze

  # What has a clip in it, as a console shows it.
  HOLDERS = [
    CLIP,
    CLIP.following(over: 0.1, rate: 48_000),
    CLIP.over(CLIP),
    DESK.play(:bed, CLIP, at: 0.0),
    Foley::Level.of([CLIP], rate: 48_000).tap(&:loudness).tap(&:peak),
    Foley::Wave.new([CLIP], rate: 48_000),
  ].freeze

  def test_an_error_about_a_recording_is_short_enough_to_read = MISTAKES.each { |mistake| assert_operator assert_raises(TypeError, &mistake).message.size, :<, 1000 }

  def test_what_has_a_clip_in_it_is_short_as_text_and_in_a_console = HOLDERS.product(%i[inspect to_s pretty_inspect]) { |holder, shown| assert_operator holder.public_send(shown).size, :<, 1000, "#{holder.class}##{shown}" }

  def test_a_clip_shows_how_long_it_is_and_the_sample_that_lands
    assert_equal "#<data Foley::Clip 48000 samples, lead=nil>", CLIP.inspect
    assert_equal "#<data Foley::Clip 1 sample, lead=0>", Foley::Clip.new([0.5], 0).to_s
    assert_equal "#<data Foley::Clip 0 samples, lead=nil>\n", Foley::Clip.new([]).pretty_inspect
  end

  def test_an_array_of_clips_given_as_a_sound_is_told_what_to_do
    error = assert_raises(TypeError) { DESK.play(:bed, [CLIP, Foley::Clip.new([0.5])] * 100, at: 0.0) }

    assert_equal "an Array of clips (200, of up to 48000 samples) isn't a sound: play each, or mix them with Foley::Clip.mix", error.message
  end

  def test_an_array_of_other_things_given_as_a_sound_shows_them = [[], [CLIP, :kick]].each do |given|
    error = assert_raises(TypeError) { Foley::Sound.of(given) }

    assert_equal "#{given.inspect} isn't a sound, which is anything with a voice(take), or with a length and a level(time)", error.message
  end
end
