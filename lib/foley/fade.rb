# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Fade
    def initialize(size, samples)
      @size = size
      @span = [samples, size].min.to_f
    end

    def call(level, index) = (index < @size - @span) ? level : level * (@size - index) / @span
  end

  private_constant :Fade
end
