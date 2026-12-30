# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Wave
    HEADER = "a4Va4a4VvvVVvva4V"
    private_constant :HEADER

    def initialize(clips, rate:, loudest: nil, peak: nil)
      @clips = clips
      @rate = rate
      @trim = Trim.new(loudest, peak)
    end

    def encoded
      data = pcm
      (header(data.bytesize) + data).b
    end

    private def pcm = Pcm.new(@trim.gain(@clips, @rate)).pack(frames)

    private def frames = @clips.map(&:levels).transpose.flatten

    private def header(bytes)
      channels = @clips.size
      block = 2 * channels
      ["RIFF", 36 + bytes, "WAVE", "fmt ", 16, 1, channels, @rate, @rate * block, block, 16, "data", bytes].pack(HEADER)
    end
  end
end
