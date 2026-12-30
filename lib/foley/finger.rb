# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Finger
    LOUDNESS = 0.1
    FALL = 0.004

    def initialize(sound, take) = @noise = WhiteNoise.new(sound, take)

    def scrape(time) = @noise.next * LOUDNESS * Curve.fall(time, FALL)
  end

  private_constant :Finger
end
