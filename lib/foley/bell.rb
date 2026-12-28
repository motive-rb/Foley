# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Bell < Measured.define(:pitch, :partials, :decay, :damping, :attack, :length, but: [:partials])
    include Instrument

    def sounding(take) = Ringing.new(self, take)

    def ringers = partials.map { ringer(it.ratio, it.level) }

    private def ringer(ratio, loudness) = Ringer.new(turns(ratio), loudness, damping + ratio, decay)

    private def turns(ratio) = Curve::TURN * pitch * ratio
  end
end
