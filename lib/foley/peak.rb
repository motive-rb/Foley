# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Peak
    HALF_WIDTH = 50.0

    def self.away(hertz) = Math.hypot(hertz, HALF_WIDTH)

    def initialize(pitch)
      @pitch = pitch
      @strength = Peak.away(pitch) ** 2
    end

    def share(hertz) = @strength / (Peak.away(hertz - @pitch) * Peak.away(hertz + @pitch))
  end

  private_constant :Peak
end
