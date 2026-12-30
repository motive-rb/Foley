# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Outline
    def self.turned(roots, gains) = Clip.new(roots.each_with_index.map { |root, index| root * gains.fetch(index) })

    def initialize(roots, rate)
      @roots = roots
      @rate = rate
      @span = Span.new(0, roots.map(&:size).max.to_i)
    end

    def loudness(gains) = Meter.new(@roots.map { Energy.new(Outline.turned(it, gains)) }, @rate).loudness(@span)
  end

  private_constant :Outline
end
