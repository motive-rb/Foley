# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# tasks/run_tests.rb loads Minitest before this file, and Poka-Yoke Mutation
# doesn't.
require "minitest"
require "foley"

Ramp = Data.define(:size, :asked) do
  include Foley::Sound

  def initialize(size:, asked: []) = super

  def voice(*) = Foley::Voice.new(size:, level: -> (index) { asked << index and index.to_f })
end

class Knob
  attr_reader :asked

  def initialize(&level)
    @level = level
    @asked = []
  end

  def at(time) = (@asked << time) && @level.call(time)
end
