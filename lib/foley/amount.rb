# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  module Amount
    def self.check(unit, **given) = given.each { |name, amount| Numeric === amount || raise(TypeError, "#{name} takes a number of #{unit}, not #{amount.inspect}") }
  end

  private_constant :Amount
end
