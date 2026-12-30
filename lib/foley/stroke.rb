# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Stroke
    def initialize(note, seat, chance)
      @onset = Onset.new(note, seat, chance)
      @ending = Ending.new(note, seat, chance)
      @human = chance.human
    end

    def since(time) = @onset.since(time)

    def level(time) = @onset.level(time) * @ending.level(time)

    def octave(time) = Math.log2(brightness(time) ** @human)

    private def brightness(time) = @onset.spoken(time) * @ending.left(time)
  end

  private_constant :Stroke
end
