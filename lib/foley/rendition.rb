# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Rendition
    def initialize(notes, stroke, touch)
      @notes = notes
      @stroke = stroke
      @touch = touch
    end

    def level(time) = @stroke.level(time)

    def since(time) = @stroke.since(time)

    def strength(time) = written(time).heard.strength

    def note(time) = @touch.on(written(time), since(time)).tilted(@stroke.octave(time))

    private def written(time) = @notes.nearest_to(time)
  end

  private_constant :Rendition
end
