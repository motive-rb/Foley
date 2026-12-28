# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  module Sound
    def self.check(*sounds) = sounds.each do |sound|
      sound.public_method(:voice)
    rescue NameError
      raise TypeError, "#{sound.inspect} isn't a sound, which is anything that answers voice(take)"
    end

    def over(sound) = Layers.new(self, sound)

    def followed_by(sound) = Sequence.new(self, sound)

    def delayed(seconds) = Delayed.new(self, seconds)

    def backward = Backward.new(self)

    def through(filter) = Filtered.new(self, filter)

    def shaped(level) = Shaped.new(self, level)

    def varied(variation) = Varied.new(self, variation)

    def landing(moment) = Landing.new(self, moment)
  end
end
