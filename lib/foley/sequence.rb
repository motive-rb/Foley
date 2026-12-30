# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Sequence < Data.define(:first, :second)
    include Sound

    def initialize(first:, second:)
      super
      Sound.check(first, second)
    end

    def voice(take)
      before = take.render(first)
      before.over(take.render(second).delayed(before.size))
    end
  end

  private_constant :Sequence
end
