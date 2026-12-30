# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  module Rule
    def self.check(rule, given) = yield(given) || raise(ArgumentError, "#{rule}, and not #{given.inspect}")
  end

  private_constant :Rule
end
