# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Backward < Data.define(:sound)
    include Sound

    def initialize(sound:)
      super
      Sound.check(sound)
    end

    def voice(take) = take.render(sound).backward
  end

  private_constant :Backward
end
