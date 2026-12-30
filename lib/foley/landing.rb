# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Landing < Measured.define(:sound, :moment, but: [:sound])
    include Sound

    def initialize(**)
      super
      Sound.check(sound)
      Take.check(landing: moment)
    end

    def voice(take) = take.render(sound).with(lead: take.round(moment))
  end

  private_constant :Landing
end
