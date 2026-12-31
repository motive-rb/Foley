# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Sliding
    def initialize(slide, take)
      @slide = slide
      @size = take.round(slide.length)
      noise = WhiteNoise.new(slide, take)
      @noises = slide.filters(take.rate).map { ColoredNoise.new(noise, it) }
    end

    def call(index) = textured(Slide.swell(index.to_f / @size))

    private def textured(swell)
      # The grain is an argument so that it draws first: the band and the sheen draw from the same noise.
      rubbed(swell, @slide.rough(drawn(0)))
    end

    private def rubbed(swell, rough) = blended * swell * rough

    private def blended = @slide.blend(drawn(1), drawn(2))

    private def drawn(filter) = @noises.fetch(filter).next
  end

  private_constant :Sliding
end
