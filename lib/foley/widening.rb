# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Widening
    GROWTH = 0.3
    UNEVEN = 0.25 # Six violinists' width varied by 0.04 in 0.14 semitones (Yang, Chew, and Rajab, Vibrato Performance Style, 2013, Table 3).

    def initialize(shake, chance)
      @width = shake.width
      @after = shake.after
      @uneven = chance.wander(UNEVEN)
    end

    def at(time) = @width * grown(time) * (1 + @uneven.at(time))

    private def grown(time) = ((time - @after) / GROWTH).clamp(0.0, 1.0)
  end

  private_constant :Widening
end
