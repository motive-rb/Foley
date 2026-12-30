# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Note < Data.define(:pitch, :loudnesses)
    def self.audible(notes, rate) = notes.first.sines(below: rate / 2.0 / highest(notes))

    def self.highest(notes) = notes.map(&:height).max #: Float

    def height = pitch.abs

    def sines(below:) = Sines.new(loudnesses.select.with_index(1) { |_, number| number < below })
  end

  private_constant :Note
end
