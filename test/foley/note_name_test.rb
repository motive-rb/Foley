# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# A note's pitch, asked for by its name in scientific pitch notation.
class NoteNameTest < Minitest::Test
  def test_an_e_flat_is_311_13_hertz = assert_in_delta(311.13, Foley.hertz("Eb4"), 0.005)

  def test_each_letter_is_its_note_in_the_octave_of_middle_c = assert_numbers({ "C4" => 60, "D4" => 62, "E4" => 64, "F4" => 65, "G4" => 67, "A4" => 69, "B4" => 71 })

  def test_a_sharp_is_a_semitone_up_and_a_flat_one_down = assert_numbers({ "D#4" => 63, "Eb4" => 63, "Bb2" => 46 })

  def test_the_octave_goes_with_the_letter = assert_numbers({ "Cb4" => 59, "B#3" => 60 })

  def test_octaves_go_below_0_and_past_9 = assert_numbers({ "C-1" => 0, "A-1" => 9, "A0" => 21, "C10" => 132 })

  def test_text_that_isnt_a_notes_name_is_an_error_that_shows_it = ["H4", "eb4", "E4 ", " E4", "E4\n", "", "E", "4", "E\u266d4", "C##4", "Cbb4", "C+4", "C04", "C-0", "C4.0", "C\xFF4"].each do |text|
    assert_refused ArgumentError, "#{text.inspect} isn't a note's name, which is a letter from A to G, then # or b if it's sharp or flat, then the octave, as in Eb4", text
  end

  def test_what_is_neither_a_number_nor_text_is_a_type_error = [nil, :C4, ["C4"]].each { assert_refused TypeError, "hertz takes a MIDI note's number or its name, such as Eb4, not #{it.inspect}", it }

  private def assert_refused(error, message, note) = assert_equal(message, assert_raises(error) { Foley.hertz(note) }.message)

  private def assert_numbers(numbers) = assert_equal(numbers.values.map { Foley.hertz(it) }, numbers.keys.map { Foley.hertz(it) })
end
