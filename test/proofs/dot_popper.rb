# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "digest"
require "json"
require "foley"

# Dot Popper's sounds, as Dot Popper renders them with Foley. Each sound is a
# patch: tones placed at a time with a volume, in the middle, so that either
# side is the whole of it, normalized so that the loudest level is 0.9.
# dot_popper.json holds each patch's notes, and the SHA-256 of its WAVE file.
# The file of a patch without noise holds, in 16 bits, the samples that Dot
# Popper's own synthesizer made of it.
module DotPopperProof
  RATE = 44_100
  PEAK = 0.9
  SOUNDS = JSON.parse(File.read(File.join(__dir__, "dot_popper.json")))

  # A patch's samples. Dot Popper starts each note at the sample playing at
  # its time, sizes the patch to hold its last note's end, and normalizes
  # by multiplying by PEAK / loudest.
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
