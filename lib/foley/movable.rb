# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  module Movable
    def at(time) = changed { Setting.at(it, Measured.of(time)) }

    def smooth = moves? ? changed { |setting| Automation.new { Setting.at(setting, it) } } : self

    def factor(take) = moves? ? Ride.new(take) { yield at(it) } : yield(self)

    def moves? = settings.values.any? { Setting.moves?(it) }

    private def changed(&) = with(**settings.transform_values(&))
  end

  private_constant :Movable
end
