# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Varied < Data.define(:sound, :variation)
    include Sound

    def initialize(**)
      super
      Sound.check(sound)
    end

    def voice(take) = take.varied(variation).render(sound)
  end

  private_constant :Varied
end
