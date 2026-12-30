# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Played < Data.define(:instrument, :clock)
    include Instrument

    def length = instrument.length

    def sounding(take) = clock.new(instrument, take)
  end

  private_constant :Played
end
