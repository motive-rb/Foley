# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Strip < Data.define(:gain, :filter, :share, :dips, :under, :recovery)
    UNTOUCHED = { gain: 1.0, filter: nil, share: 1.0, dips: 0.0, under: nil, recovery: 0.25 }.freeze
    FALL = 0.005

    def initialize(**settings)
      settings = UNTOUCHED.merge(settings)
      super
    end

    def strikes(desk) = under ? desk.strikes(under) : []

    def dip(take) = Dip.new(dips, take.round(FALL), take.round(recovery))

    def sent = gain * share / 2.0
  end
end
