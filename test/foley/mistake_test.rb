# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# What can't be a setting or a sound is an error where it's given, before
# anything is rendered.
class MistakeTest < Minitest::Test
  Fader = Foley.const_get(:Fader)
  Backward = Foley.const_get(:Backward)
  Delayed = Foley.const_get(:Delayed)
  Filtered = Foley.const_get(:Filtered)
  Landing = Foley.const_get(:Landing)
  Layers = Foley.const_get(:Layers)
  Sequence = Foley.const_get(:Sequence)
  Shaped = Foley.const_get(:Shaped)
  Varied = Foley.const_get(:Varied)

  KNOCK = Foley::Clip.new([1.0, 0.5])
  DESK = Foley::Desk.new(seconds: 1.0)

  HORN = Foley::Horn.new(pitch: 100.0, harmonics: [1.0], breath: 1.0, attack: 0.0, release: 0.0, length: 0.1)

  MOUTH = Foley::Mouth.new(pitch: 100.0, vowel: :ah, attack: 0.0, release: 0.0, length: 0.1)

  # Each place that takes a setting, by the setting's name.
  SETTINGS = {
    gain: [-> { DESK.play(:pad, KNOCK, at: 0.0, gain: it) }, -> { DESK.strip(:pad, gain: it) }, -> { Fader.new(gain: it) }],
    pan: [-> { DESK.play(:pad, KNOCK, at: 0.0, pan: it) }, -> { Fader.new(pan: it) }],
    share: [-> { DESK.strip(:pad, share: it) }],
    dips: [-> { DESK.strip(:pad, dips: it) }],
    pitch: [-> { Foley::Filter.new(:lowpass, it, 0.7) }, -> { HORN.with(pitch: it) }, -> { MOUTH.with(pitch: it) }],
    q: [-> { Foley::Filter.new(:lowpass, 400.0, it) }],
    breath: [-> { HORN.with(breath: it) }],
    level: [-> { KNOCK.shaped(it) }],
  }.freeze

  # Each place that takes a sound.
  SOUNDS = [
    -> { DESK.play(:pad, it, at: 0.0) },
    -> { Foley::Clip.record(it, Foley::Take.new(rate: 1000, seed: 1)) },
    -> { Foley::Sound.of(it) },
    -> { KNOCK.over(it) },
    -> { KNOCK.followed_by(it) },
    -> { Layers.new(it, KNOCK) },
    -> { Sequence.new(it, KNOCK) },
    -> { Delayed.new(it, 0.1) },
    -> { Backward.new(it) },
    -> { Filtered.new(it, Foley::Filter.new(:lowpass, 400.0, 0.7)) },
    -> { Shaped.new(it, 1.0) },
    -> { Varied.new(it, 1) },
    -> { Landing.new(it, 0.1) },
  ].freeze

  BAND = Foley::Filter.new(:lowpass, 400.0, 0.7)

  # Each place that needs a filter, by its name there.
  FILTERS = {
    filter: [
      -> { KNOCK.through(it) },
      -> { Filtered.new(KNOCK, it) },
      -> { Foley::Burst.new(filter: it, attack: 0.001, fall: 0.01, length: 0.1) },
      -> { Foley::Puff.new(filter: it, attack: 0.001, fall: 0.01, length: 0.1) },
    ],
    band: [
      -> { Foley::Slide.new(band: it, sheen: BAND, grain: BAND, shimmer: 0.1, roughness: 6.0, length: 0.1) },
      -> { Foley::Swish.new(band: it, span: 800.0, curve: 1.3, length: 0.1) },
      -> { Foley::Scrape.new(band: it, span: 800.0, every: 16, length: 0.1) },
    ],
    sheen: [-> { Foley::Slide.new(band: BAND, sheen: it, grain: BAND, shimmer: 0.1, roughness: 6.0, length: 0.1) }],
    grain: [-> { Foley::Slide.new(band: BAND, sheen: BAND, grain: it, shimmer: 0.1, roughness: 6.0, length: 0.1) }],
  }.freeze

  # Each place that takes a time, by its name there.
  TIMES = {
    at: [-> { DESK.play(:pad, KNOCK, at: it) }],
    delayed: [-> { KNOCK.delayed(it) }, -> { Delayed.new(KNOCK, it) }],
    landing: [-> { KNOCK.landing(it) }, -> { Landing.new(KNOCK, it) }],
  }.freeze

  def test_a_setting_thats_no_number_and_cant_move_is_an_error_that_names_it = SETTINGS.each { |name, places| places.product([nil, "0.8"]) { |place, given| assert_refused "#{name} takes a number or anything that answers at(time), not #{given.inspect}", place, given } }

  def test_something_that_isnt_a_sound_is_an_error_where_it_becomes_part_of_one = SOUNDS.product([nil, 3, :trumpet, Foley::Take.new(rate: 1000, seed: 1)]) { |place, given| assert_refused "#{given.inspect} isn't a sound, which is anything with a voice(take), or with a length and a level(time)", place, given }

  def test_something_that_isnt_a_filter_is_an_error_where_a_sound_gets_it = FILTERS.each { |name, places| places.product([nil, "x"]) { |place, given| assert_refused "#{name} takes a Foley::Filter, not #{given.inspect}", place, given } }

  def test_something_that_isnt_a_shake_is_an_error_where_someone_who_shakes_gets_it = [HORN, MOUTH].product([nil, 20.0]) { |player, given| assert_refused "shake takes a Foley::Shake, not #{given.inspect}", -> { player.with(shake: it) }, given }

  def test_a_strip_takes_a_filter_or_nil_and_nothing_else
    ["x", false].each { |given| assert_refused "filter takes a Foley::Filter, not #{given.inspect}", -> { DESK.strip(:pad, filter: it) }, given }
    assert_nil DESK.strip(:pad, filter: nil).strips.fetch(:pad).filter
  end

  def test_a_time_that_isnt_a_number_is_an_error_where_its_given = TIMES.each { |name, places| places.product([nil, "1"]) { |place, given| assert_refused "#{name} takes a number of seconds, not #{given.inspect}", place, given } }

  private def assert_refused(message, place, given) = assert_equal(message, assert_raises(TypeError) { place.call(given) }.message)
end
