# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Wave
    HEADER = "a4Va4a4VvvVVvva4V"
    private_constant :HEADER

    def initialize(clips, rate:, loudest: nil)
      @clips = clips
      @rate = rate
      @loudest = loudest
    end

    def encoded
      data = pcm
      (header(data.bytesize) + data).b
    end

    private def pcm = Pcm.new(gain).pack(frames)

    private def frames = @clips.map(&:levels).transpose.flatten

    private def gain = (@loudest && loudest_sample.positive?) ? ceiling / loudest_sample : 1.0

    private def loudest_sample = @clips.map(&:loudest).max #: Float

    def ceiling = 10 ** (@loudest.to_f / 20.0) #: Float
    private :ceiling #: Float

    private def header(bytes)
      channels = @clips.size
      block = 2 * channels
      ["RIFF", 36 + bytes, "WAVE", "fmt ", 16, 1, channels, @rate, @rate * block, block, 16, "data", bytes].pack(HEADER)
    end
  end
end
