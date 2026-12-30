# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  module Loudest
    def self.of(levels) = levels.map(&:abs).max.to_f
  end

  private_constant :Loudest
end
