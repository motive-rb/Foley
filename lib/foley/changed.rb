# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Changed
    def initialize(level, change)
      @level = level
      @change = change
    end

    def call(index) = @change.call(@level.call(index) * 1.0, index)
  end

  private_constant :Changed
end
