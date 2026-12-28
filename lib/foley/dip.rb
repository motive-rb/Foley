# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Dip < Data.define(:depth, :fall, :recovery)
    def apply(clips, strikes)
      dips = Dips.new(self, strikes, clips.first.size)
      clips.map { it.map(dips) }
    end

    def nearness = falling + returning

    def loss(nearness) = Channel.new(nearness.size).add(nearness, 0, depth).clip.levels

    private def falling = Array.new(fall) { it.fdiv(fall) }

    private def returning = Array.new(recovery) { 1 - it.fdiv(recovery) }
  end

  private_constant :Dip
end
