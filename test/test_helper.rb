# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# Poka-Yoke Mutation loads this file before the tests, which don't load Minitest
# themselves: in the gate, tasks/run_tests.rb has loaded it.
require "minitest"
require "foley"

# A sound whose level at each sample is its index, and which notes each
# index it is asked for.
Ramp = Data.define(:size, :asked) do
  include Foley::Sound

  def initialize(size:, asked: []) = super

  def voice(*) = Foley::Voice.new(size:, level: -> (index) { asked << index and index.to_f })
end

# A setting that gives what its block does at each time, and notes the times it
# is asked for. It answers nothing else, not even what every object does.
class Knob < BasicObject
  attr_reader :asked

  def initialize(&level)
    @level = level
    @asked = []
  end

  def at(time) = (@asked << time) && @level.call(time)
end
