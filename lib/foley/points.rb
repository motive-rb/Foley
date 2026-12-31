# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Points
    def self.check(unit, **settings) = settings.each do |name, given|
      (Hash === given) ? measured(unit, name, given) : Setting.check(name => given)
    end

    def self.measured(unit, name, points) = timed(name, points).each_value { Amount.check("#{unit} at each point", name => it) }

    def self.timed(name, points)
      Rule.check("#{name} takes at least one point", points, &:any?)
      points.each_key { Amount.check("seconds for each point", name => it) }
    end

    def self.of(given) = (Hash === given) ? new(given) : given

    def self.share(time, start, stop) = (start == stop) ? 0.0 : (time - start) / (stop - start)

    def initialize(points) = @points = points.sort_by(&:first)

    def at(time) = blend(time) { it }

    def blend(time)
      start, from = reached(time)
      stop, to = coming(time)
      Automation.between(yield(from), yield(to), Points.share(time, start, stop))
    end

    private def reached(time) = @points.reverse_each.find { |start, _| start <= time } || @points.fetch(0)

    private def coming(time) = @points.find { |start, _| start > time } || @points.fetch(-1)
  end

  private_constant :Points
end
