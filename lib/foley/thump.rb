# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Thump < Measured.define(:pitch, :drop, :glide, :fall, :attack, :length)
    include Instrument

    def sounding(take) = Thumping.new(self, take)

    def frequency(time) = pitch * (1 - dropped(time))

    private def dropped(time) = drop * (1 - Curve.fall(time, glide))

    def shape(level, time) = level * Curve.fall(time, fall) * Curve.rise(time, attack)
  end
end
