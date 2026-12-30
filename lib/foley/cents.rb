# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  module Cents
    def self.between(from, to) = 1200 * Math.log2(to / from)

    def self.factor(cents) = 2.0 ** (cents / 1200) #: Float
  end

  private_constant :Cents
end
