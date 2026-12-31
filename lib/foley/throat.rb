# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Throat
    LENGTH = 1 / 70.0 # A sound is rough when it gets louder and quieter 30 to 150 times a second (https://pmc.ncbi.nlm.nih.gov/articles/PMC7192923/).
    UNEVEN = 0.5
    DEPTH = 0.75
    VARIED = 0.25

    def initialize(rough, chance)
      @rough = rough.clamp(0.0, 1.0)
      @chance = chance
    end

    def flap(start) = Flap.new(start, length, @rough * depth)

    private def length = LENGTH * (2 ** @chance.lean(UNEVEN)) #: Float

    private def depth = (DEPTH + @chance.lean(VARIED)).clamp(0.0, 1.0)
  end

  private_constant :Throat
end
