# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Ride
    def initialize(take, &)
      @take = take
      @factor = Automation.new(&)
    end

    def apply(levels) = levels.map.with_index { |level, index| call(level, index) }

    def call(level, index) = level * at(index)

    private def at(index) = @factor.at(@take.time(index))
  end

  private_constant :Ride
end
