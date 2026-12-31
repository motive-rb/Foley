# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "digest"
require "json"
require "foley"

# These are Dot Popper's patches. The file of each one without noise has the same
# 16-bit samples as Dot Popper's synthesizer made of it.
module DotPopperProof
  RATE = 44_100
  PEAK = 0.9
  SOUNDS = JSON.parse(File.read(File.join(__dir__, "dot_popper.json")))

  # Dot Popper rounds a start down to a sample and the end up, and multiplies by
  # PEAK / loudest. Clip#normalized multiplies before it divides, which rounds
  # differently.
  def self.render(notes)
    take = Foley::Take.new(rate: RATE, seed: 1)
    empty = Foley::Desk.new(seconds: take.time(take.ceil(notes.map { it["start"] + it["length"] }.max)))
    desk = notes.each_with_index.reduce(empty) { |mix, (note, index)| mix.play(:patch, tone(note), at: take.time(take.floor(note["start"])), gain: note["volume"], variation: index) }
    clip = desk.record(take).first
    clip.loudest.zero? ? clip : clip.scaled(PEAK / clip.loudest)
  end

  def self.tone(note) = Foley::Tone.new(wave: note["wave"].to_sym, **note.slice("from", "to", "length", "attack").transform_keys(&:to_sym))

  def self.names = SOUNDS.map { it["name"] }

  def self.digest(name) = Digest::SHA256.hexdigest(wave(SOUNDS.find { it["name"] == name }.fetch("notes")))

  def self.wave(notes) = Foley::Wave.new([render(notes)], rate: RATE).encoded
end
