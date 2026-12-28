# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Band < Data.define(:powers, :first, :step)
    def power = powers.sum

    def strongest = pitch(powers.index(powers.max).to_i)

    def mean = weighed.sum / power

    private def weighed = powers.each_with_index.map { |power, index| power * pitch(index) }

    private def pitch(index) = (first + index) * step
  end

  private_constant :Band
end
