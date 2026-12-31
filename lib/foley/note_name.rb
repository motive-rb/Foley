# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class NoteName
    PATTERN = /\A(?<letter>[A-G])(?<shift>[#b]?)(?<octave>0|-?[1-9][0-9]*)\z/

    NATURALS = { "C" => 0, "D" => 2, "E" => 4, "F" => 5, "G" => 7, "A" => 9, "B" => 11 }.freeze

    SHIFTS = { "" => 0, "#" => 1, "b" => -1 }.freeze

    def self.midi(note)
      return new(note).midi unless Numeric === note

      note #: Float
    end

    def self.parts(name) = PATTERN.match(bytes(name)) ||
      raise(ArgumentError, "#{name.inspect} isn't a note's name, which is a letter from A to G, then # or b if it's sharp or flat, then the octave, as in Eb4")

    def self.bytes(name)
      # Matching text that's invalid in its encoding raises an error that doesn't show the text.
      (String === name) ? name.b : raise(TypeError, "hertz takes a MIDI note's number or its name, such as Eb4, not #{name.inspect}")
    end
    private_class_method :bytes

    def initialize(name) = @parts = NoteName.parts(name)

    def midi = (12 * (octave + 1)) + semitones

    private def octave = Integer(part(:octave), 10)

    private def semitones = NATURALS.fetch(part(:letter)) + SHIFTS.fetch(part(:shift))

    private def part(key) = @parts[key].to_s
  end

  private_constant :NoteName
end
