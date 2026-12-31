# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# A voice: its vowels, the points that it goes along, its size, and its growl.
class MouthTest < Minitest::Test
  TURN = 2 * Math::PI
  RATE = 8000
  # A tenth of a second holds whole turns of every harmonic.
  MOUTH = Foley::Mouth.new(pitch: 100.0, vowel: :ah, attack: 0.0, release: 0.0, length: 0.1, human: 0)

  # The means of Hillenbrand et al. (1995) for men, in hertz.
  PEAKS = {
    ah: [756, 1309, 2535, 3684],
    ae: [591, 1930, 2595, 3642],
    aw: [656, 1023, 2521, 3520],
    ee: [343, 2323, 3001, 3658],
    eh: [588, 1803, 2604, 3699],
    er: [475, 1379, 1711, 3335],
    ih: [429, 2034, 2687, 3628],
    oh: [498, 910, 2459, 3384],
    oo: [380, 992, 2355, 3378],
    uh: [621, 1181, 2548, 3564],
  }.freeze

  PEAKS.each do |vowel, peaks|
    define_method(:"test_the_peaks_of_#{vowel}_are_where_people_have_them") do
      waves = levels(MOUTH.with(vowel:, pitch: 20.0))
      loudest = peaks.map { |peak| (-8..8).map { (peak / 20.0).round + it }.max_by { |number| number * share(waves, 20.0 * number) } * 20 }

      peaks.zip(loudest) { |peak, hertz| assert_in_delta peak, hertz, 30 }
    end
  end

  # Klatt's product of resonances (1980), for the second harmonic beside the first.
  def test_each_peak_multiplies_the_others
    let = -> (hertz) { [*PEAKS.fetch(:ah), 4500, 5500, 6500, 7500].inject(1.0) { |share, peak| share * ((peak ** 2) + 2500) / Complex(2500 + (peak ** 2) - (hertz ** 2), 100 * hertz).abs } }

    assert_in_delta 0.5 * let.(200) / let.(100), loudness(MOUTH, 200.0) / loudness(MOUTH, 100.0), 1e-9
  end

  def test_an_exact_voice_is_as_loud_whatever_it_sings = [100.0, 170.0, 1100.0].product(PEAKS.keys) { |pitch, vowel| assert_in_delta 1.0, MOUTH.with(pitch:, vowel:).note(0.0).heard.loudnesses.sum, 1e-9 }

  def test_a_pitch_goes_along_points_in_straight_lines_and_stays_at_either_end
    along = -> (time) { 100.0 + (((time - 0.02) / 0.05).clamp(0.0, 1.0) * 100.0) }

    assert_all_close levels(MOUTH.with(pitch: Knob.new(&along))), levels(MOUTH.with(pitch: { 0.02 => 100.0, 0.07 => 200.0 }))
  end

  def test_the_order_of_points_makes_no_difference = assert_equal levels(MOUTH.with(pitch: { 0 => 100, 0.05 => 150, 0.1 => 90 })), levels(MOUTH.with(pitch: { 0.1 => 90, 0 => 100, 0.05 => 150 }))

  def test_one_vowel_glides_into_the_next_and_stays_at_either_end
    gliding = levels(MOUTH.with(vowel: { 0.03 => :ah, 0.06 => :oo }))

    assert_all_close levels(MOUTH).first(240), gliding.first(240)
    assert_all_close levels(MOUTH.with(vowel: :oo)).last(320), gliding.last(320)
  end

  def test_halfway_between_two_vowels_the_peaks_are_halfway = assert_equal [568.0, 1150.5, 2445.0, 3531.0], Foley.const_get(:Vowel).peaks({ 0.0 => :ah, 0.5 => :oo }, 0.25)

  def test_a_vowel_that_foley_doesnt_have_is_an_error_that_lists_those_there_are = [[:oy, ":oy"], ["ah", '"ah"'], [nil, "nil"], [{ 0.0 => :ah, 1.0 => :oy }, ":oy"]].each do |vowel, shown|
    assert_equal "a vowel is :ah, :ae, :aw, :ee, :eh, :er, :ih, :oh, :oo, or :uh, and not #{shown}", assert_raises(ArgumentError) { MOUTH.with(vowel:) }.message
  end

  def test_points_need_a_point = %i[pitch vowel].each { |name| assert_equal "#{name} takes at least one point, and not {}", assert_raises(ArgumentError) { MOUTH.with(name => {}) }.message }

  def test_a_point_is_a_number_of_seconds_and_a_pitch_is_a_number_there
    { { nil => 100.0 } => "seconds for each", { 0.0 => nil } => "hertz at each" }.each do |pitch, unit|
      assert_equal "pitch takes a number of #{unit} point, not nil", assert_raises(TypeError) { MOUTH.with(pitch:) }.message
    end
    assert_equal 'vowel takes a number of seconds for each point, not "0"', assert_raises(TypeError) { MOUTH.with(vowel: { "0" => :ah }) }.message
  end

  # The second harmonic of a mouth twice as large, singing an octave lower, is where the
  # first one's is against its peaks.
  def test_a_mouth_twice_as_large_has_its_peaks_half_as_high = [2, 7, 13].each { assert_in_delta loudness(MOUTH.with(pitch: 200.0), 200.0 * it), loudness(MOUTH.with(size: 2), 100.0 * it), 1e-9 }

  def test_a_mouth_has_a_size = [0.0, -1.0, nil].each { |size| assert_equal "size is a number above 0, and not #{size.inspect}", assert_raises(ArgumentError) { MOUTH.with(size:) }.message }

  def test_the_peaks_stay_where_they_are_when_a_throat_shakes
    note = MOUTH.note(0.0)
    still, bent = [note, note.bent(1200.0)].map { |sung| sung.heard.loudnesses.zip(sung.loudnesses).map { |heard, loudness| heard / loudness } }

    assert_all_close still.values_at(1, 3, 5), bent.first(3)
  end

  def test_a_harmonic_at_half_the_rate_or_above_is_left_out = assert_all_close [0.0, 0.0], [8000 - 4500.0, 8000 - 6000.0].map { loudness(MOUTH.with(pitch: 1500.0), it) }

  def test_a_pitch_too_high_for_the_rate_or_of_0_is_silent = [5000.0, 0.0].each { assert_equal [0.0], levels(MOUTH.with(pitch: it)).uniq }

  # 30 hertz above a harmonic, where a smooth voice has nothing, and 70 flaps a second put
  # what they take from the next one.
  def test_a_voice_gets_rougher_as_far_as_1
    noise = [0.0, 0.5, 1.0].map { between(MOUTH.with(rough: it)) }

    assert_in_delta 0.0, noise.first, 1e-9
    assert_equal noise.sort, noise.uniq
    assert_equal [levels(MOUTH), levels(MOUTH.with(rough: 1.0))], [-0.1, 3].map { levels(MOUTH.with(rough: it)) }
  end

  def test_an_exact_growl_flaps_70_times_a_second
    kept = levels(MOUTH.with(rough: 1.0)).zip(levels(MOUTH))

    [0, 40, 57, 700].each { |index| assert_in_delta kept.fetch(index).last * (1 - (0.75 * (Math.sin(Math::PI * 70 * index / RATE) ** 2))), kept.fetch(index).first, 1e-9 }
  end

  def test_no_two_flaps_of_a_growl_are_alike
    flaps = throat.then { |loose| Array.new(200) { loose.flap(0.0) } }

    assert_equal [200, 200], [flaps.map(&:length).uniq.size, flaps.map(&:depth).uniq.size]
    flaps.each do |flap|
      assert_in_delta 0.0, Math.log2(flap.length * 70), 0.5
      assert_in_delta 0.75, flap.depth, 0.25
    end
  end

  def test_each_flap_starts_when_the_one_before_it_stops
    growl = Foley.const_get(:Growl).new(throat, Foley::Take.new(rate: RATE, seed: 1))
    first, second = throat.then { |loose| loose.flap(0.0).then { [it, loose.flap(it.stop)] } }
    index = (((second.start + second.stop) / 2) * RATE).round

    assert_in_delta 1 - second.depth, Array.new(index + 1) { growl.call(1.0, it) }.last, 0.01
    refute_in_delta first.depth, second.depth, 0.02
  end

  def test_someone_far_from_exact_still_growls = assert levels(MOUTH.with(human: 6, rough: 1.0)).all?(&:finite?)

  def test_someone_sings_unless_you_say_otherwise
    sung = Foley::Mouth.new(pitch: 100.0, vowel: :ah, attack: 0.0, release: 0.0, length: 0.1)

    assert_equal [1.0, 0.0, 1.0, Foley::Shake.new(width: 0.0)], [sung.size, sung.rough, sung.human, sung.shake]
    assert_equal levels(sung), levels(sung)
    assert_equal 3, [levels(sung), levels(sung, seed: 2), levels(sung.varied(1))].uniq.size
  end

  private def assert_all_close(expected, actual) = expected.zip(actual) { |wanted, level| assert_in_delta wanted, level, 1e-9 }

  private def throat = Foley.const_get(:Throat).new(1.0, Foley.const_get(:Chance).new(1.0, Random.new(1)))

  private def levels(sound, seed: 1) = Foley::Clip.record(sound, Foley::Take.new(rate: RATE, seed:)).levels

  # How loud the sine at +hertz+ is.
  private def loudness(sound, hertz) = share(levels(sound), hertz)

  private def share(waves, hertz) = 2 * waves.each_with_index.sum { |level, index| level * Complex.polar(1.0, -TURN * hertz * index / RATE) }.abs / waves.size

  private def between(sound) = levels(sound).then { |waves| [630.0, 730.0, 830.0].sum { share(waves, it) } }
end
