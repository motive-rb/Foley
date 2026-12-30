# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  module Sustained
    include Instrument

    def self.check(human, shake)
      Chance.check(human)
      Shake.check(shake)
    end

    def sounding(take) = Sustaining.new(self, take)
  end

  private_constant :Sustained
end
