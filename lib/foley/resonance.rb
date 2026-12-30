# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Resonance < Measured.define(:pitch, :level, :q)
    def start(rate) = Biquad.new(filter, rate, filter.gains(rate).scaled(level))

    private def filter = Filter.new(:bandpass, pitch, q)
  end
end
