# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# Seeds come from a digest because Object#hash differs in every Ruby process.
require "digest"

module Foley
  class Take
    attr_reader :rate, :random

    def self.check(**times) = Amount.check("seconds", **times)

    def initialize(rate:, seed:)
      @rate = rate
      @seed = seed
      @random = Random.new(seed)
    end

    def varied(variation) = variation.zero? ? self : Take.new(rate:, seed: derived(variation))

    def render(sound) = Sound.of(sound).voice(self)

    def stream(sound)
      # By its class and not its settings, or a changed setting would bring other noise,
      # which would hide what the change does. Renaming a class changes its noise too.
      Random.new(derived(sound.class.name))
    end

    def time(index) = index.to_f / rate

    def round(seconds) = (seconds * rate).round

    def floor(seconds) = (seconds * rate).floor

    def ceil(seconds) = (seconds * rate).ceil

    private def derived(part) = Digest::SHA256.hexdigest("#{@seed}/#{part}").hex
  end
end
