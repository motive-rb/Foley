# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# Seeds come from a digest, since Object#hash differs from one Ruby process to
# the next.
require "digest"

module Foley
  class Take
    attr_reader :rate, :random

    def self.check(**times) = times.each { |name, seconds| Numeric === seconds || raise(TypeError, "#{name} takes a number of seconds, not #{seconds.inspect}") }

    def initialize(rate:, seed:)
      @rate = rate
      @seed = seed
      @random = Random.new(seed)
    end

    def varied(variation) = variation.zero? ? self : Take.new(rate:, seed: derived(variation))

    def render(sound) = Sound.of(sound).voice(self)

    def stream(sound) = Random.new(derived(sound.class.name))

    def time(index) = index.to_f / rate

    def round(seconds) = (seconds * rate).round

    def floor(seconds) = (seconds * rate).floor

    def ceil(seconds) = (seconds * rate).ceil

    private def derived(part) = Digest::SHA256.hexdigest("#{@seed}/#{part}").hex
  end
end
