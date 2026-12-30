# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  module Decibels
    def self.of(factor) = 20 * Math.log10(factor)

    def self.factor(decibels) = 10 ** (decibels.to_f / 20.0) #: Float

    def self.exact(decibels) = factor(decibels).round(9) #: Float

    def self.gain(decibels, from) = from.positive? ? factor(decibels) / from : 1.0
  end

  private_constant :Decibels
end
