# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  module Loudest
    def self.of(levels) = levels.minmax.map { it.to_f.abs }.max
  end

  private_constant :Loudest
end
