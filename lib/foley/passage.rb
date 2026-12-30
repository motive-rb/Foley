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

    def least(level) = Place.least(share(level))

    def level(place, last) = place.level(@levels.drop(last - Crests::FIRST))

    def lift(peak) = (limit > peak) ? crests.reduce(peak) { |highest, crests| crests.lift(highest) } : peak

    def samples = @levels.drop(Interpolation::REACH - 1).first(size - Crests::FIRST)

    def rows
      samples = lanes
      @interpolation.places.to_h { [it, samples * it.lanes] }
    end

    def most(near) = Place.most(near) * @loudest

    private def crests = rows.flat_map { |place, near| Crests.both(self, place, near) }

    private def share(level) = level / @loudest

    private def lanes = Lanes.of(@levels.map { (share(it) * Place::SAMPLE).round })
  end

  private_constant :Passage
end
