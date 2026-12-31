# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Clip < Measured.define(:levels, :lead, but: [:lead])
    include Sound
    include Abridged

    def self.record(sound, take, gain: 1.0) = take.render(sound).clip.scaled(gain)

    def self.mix(clips, take, at: [0] * clips.size) = Mixdown.new(take, clips, at).clip

    def initialize(levels:, lead: nil) = super

    def size = levels.size

    def voice(*) = Voice.new(size:, level: levels.method(:fetch), lead:)

    def loudest = Loudest.of(levels)

    def scaled(factor) = changed(Stretch.new(factor, 1.0))

    def normalized(to)
      from = loudest
      from.positive? ? changed(Stretch.new(to, from)) : self
    end

    def mastered(master, take) = changed(Mastering.new(master, take.rate, size))

    def map(change) = with(levels: each_changed(change))

    def faded(seconds, take) = changed(Fade.new(size, take.round(seconds)))

    def following(over:, rate:) = Follower.new(clip: self, over:, rate:)

    private def changed(change) = Measured.as_is(self.class, levels: each_changed(change), lead:)

    private def each_changed(change) = levels.each_with_index.map { |level, index| change.call(level, index) }
  end
end
