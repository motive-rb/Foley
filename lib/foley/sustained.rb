# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  module Sustained
    include Instrument

    def sounding(take) = Sustaining.new(self, take)

    def shape(level, time) = level * envelope(time)

    private def envelope(time) = Curve.rise(time, attack) * Curve.release(time, length, release)
  end

  private_constant :Sustained
end
