# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# The filters that weigh a sound as ears do, against the gains in ITU-R
# BS.1770-6: Tables 1 and 2 for 48 kHz, and Tables 4 and 5 for 96 kHz.
class WeightingTest < Minitest::Test
  Weighting = Foley.const_get(:Weighting)

  HEAD = {
    48_000 => [1.53512485958697, -2.69169618940638, 1.19839281085285, -1.69065929318241, 0.73248077421585],
    96_000 => [1.55978397166762, -2.92661847363708, 1.37813638333508, -1.84454902516884, 0.855850906534456],
  }.freeze
  LOWS = {
    48_000 => [1.0, -2.0, 1.0, -1.99004745483398, 0.99007225036621],
    96_000 => [1.00249278122733, -2.00498556245465, 1.00249278122733, -1.99501752926450, 0.995023743619322],
  }.freeze

  def test_at_48_kilohertz_the_gains_are_the_standards = assert_gains 48_000, 1e-13

  def test_at_96_kilohertz_the_gains_are_nearly_the_standards = assert_gains 96_000, 0.0002

  private def assert_gains(rate, delta)
    { Weighting::HEAD => HEAD, Weighting::LOWS => LOWS }.each do |weighting, tables|
      gains = weighting.gains(rate)

      tables.fetch(rate).zip(gains.forward + gains.backward) { |expected, gain| assert_in_delta expected, gain, delta }
    end
  end
end
