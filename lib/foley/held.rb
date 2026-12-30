# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Held
    def initialize(notes, rate, phase)
      @notes = notes
      @rate = rate
      @phase = phase
      @sines = Automation.new { Note.audible(notes.near(it), rate) }
    end

    def next(time)
      level = @sines.blend(time) { it.at(@phase) }
      @phase = (@phase + step(time)) % 1.0
      level
    end

    private def step(time) = @notes.blend(time, &:pitch) / @rate
  end

  private_constant :Held
end
