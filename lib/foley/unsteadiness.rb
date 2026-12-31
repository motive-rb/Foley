# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Unsteadiness
    CENTS = 6.0 # Eight singers who held a note straight strayed by 9.6 to 12.6 (Ternström and Friberg, STL-QPSR 30(3), 1989, Table I). That counts faster flutter, which a Wander leaves out.
    LOUDNESS = 0.5
    TILT = 0.5
    TONE = 1.5

    def initialize(chance)
      @tone = chance.lean(TONE)
      @pitch = chance.wander(CENTS)
      @loudness = chance.wander(LOUDNESS)
      @tilt = chance.wander(TILT)
    end

    def cents(time) = @pitch.at(time)

    def loudness(time) = @loudness.at(time)

    def tilt(time) = @tone + @tilt.at(time)
  end

  private_constant :Unsteadiness
end
