# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "foley"

# What someone can name from outside Foley. Each name here is a promise: adding
# one takes a minor release, and changing or removing one a major.
class PublicNamesTest < Minitest::Test
  def test_the_constants_of_a_desk_a_strip_a_fader_a_filter_and_a_wave_are_private = [Foley::Desk, Foley::Strip, Foley::Fader, Foley::Filter, Foley::Wave].each { assert_empty it.constants }
end
