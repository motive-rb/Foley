# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Filtered < Data.define(:sound, :filter)
    include Sound

    def initialize(**)
      super
      Sound.check(sound)
      Filter.check(filter:)
    end

    def voice(take) = take.render(sound).map(filter.start(take.rate))
  end

  private_constant :Filtered
end
