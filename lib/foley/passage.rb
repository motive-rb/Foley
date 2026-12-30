# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Passage
    def initialize(levels, interpolation)
      @levels = levels
      @interpolation = interpolation
      @loudest = Loudest.of(levels)
    end

    def size = @levels.size

    def limit = @loudest * @interpolation.spread

    def least(level) = ((share(level) - Place::ERROR) * Place::TAP * Place::SAMPLE).floor

    def level(place, last) = place.level(@levels.drop(last - Crests::FIRST))

    def lift(peak) = (limit > peak) ? crests.reduce(peak) { |highest, crests| crests.lift(highest) } : peak

    private def crests
      samples = lanes
      @interpolation.places.flat_map { |place| both(place, samples * place.lanes) }
    end

    private def both(place, near) = [near, -near].map { Crests.new(self, place, it) }

    private def share(level) = level / @loudest

    private def lanes = Lanes.of(@levels.map { (share(it) * Place::SAMPLE).round })
  end

  private_constant :Passage
end
