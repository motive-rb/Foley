# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Mixdown
    class Layer < Data.define(:voice, :offset)
      def extent = voice.extent.delayed(offset)

      def on(channel) = channel.add(voice.levels, offset, 1.0)
    end

    def initialize(take, clips, offsets) = @layers = clips.each_with_index.map { |clip, index| Layer.new(clip.voice(take), offsets.fetch(index)) }

    def clip = mixed.clip.with(lead: extent.lead)

    private def mixed = @layers.reduce(Channel.new(extent.size)) { |channel, layer| layer.on(channel) }

    private def extent = @layers.map(&:extent).reduce(Extent.new(size: 0, lead: nil)) { |whole, layer| whole.over(layer) }
  end

  private_constant :Mixdown
end
