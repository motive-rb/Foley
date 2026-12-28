# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  module Choice
    def self.check(what, given, choices)
      return if choices.include?(given)

      *others, last = choices.map(&:inspect)
      raise ArgumentError, "#{what} is #{others.join(', ')}, or #{last}, and not #{given.inspect}"
    end
  end

  private_constant :Choice
end
