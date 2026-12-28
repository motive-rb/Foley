# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Burst < Measured.define(:filter, :attack, :fall, :length, but: [:filter])
    include Instrument

    def initialize(**)
      super
      Filter.check(filter:)
    end

    def sounding(take) = FilteredNoise.new(self, take)

    def shape(level, time) = level * envelope(time)

    private def envelope(time) = Curve.rise(time, attack) * Curve.fall(time, fall)
  end

  class Puff < Burst
    def shape(level, time) = level * Curve.fall(time, fall) * Curve.rise(time, attack)
  end
end
