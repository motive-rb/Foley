# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Mixdown
    class Layer < Data.define(:levels, :offset)
      def reach = offset + levels.size

      def on(channel) = channel.add(levels, offset, 1.0)
    end

    def initialize(take, clips, offsets) = @layers = clips.each_with_index.map { |clip, index| Layer.new(clip.voice(take).levels, offsets.fetch(index)) }

    def clip = @layers.reduce(Channel.new(reach)) { |channel, layer| layer.on(channel) }.clip

    private def reach = [0, *@layers.map(&:reach)].max
  end
end
