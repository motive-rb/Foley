# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  module Vowel
    PEAKS = {
      ah: [756.0, 1309.0, 2535.0, 3684.0],
      ae: [591.0, 1930.0, 2595.0, 3642.0],
      aw: [656.0, 1023.0, 2521.0, 3520.0],
      ee: [343.0, 2323.0, 3001.0, 3658.0],
      eh: [588.0, 1803.0, 2604.0, 3699.0],
      er: [475.0, 1379.0, 1711.0, 3335.0],
      ih: [429.0, 2034.0, 2687.0, 3628.0],
      oh: [498.0, 910.0, 2459.0, 3384.0],
      oo: [380.0, 992.0, 2355.0, 3378.0],
      uh: [621.0, 1181.0, 2548.0, 3564.0],
    }.freeze

    def self.check(given) = Points.timed(:vowel, points(given)).each_value { Choice.check("a vowel", it, PEAKS.keys) }

    def self.points(given) = (Hash === given) ? given : { 0.0 => given }

    def self.peaks(given, time)
      vowels = Points.new(points(given))
      Array.new(4) { peak(vowels, time, it) }
    end

    def self.peak(vowels, time, place)
      # PEAKS has the means of the men in Hillenbrand et al. (https://doi.org/10.1121/1.411872),
      # from vowdata.ds in https://github.com/santiagobarreda/hillenbrand_et_al_1995.
      vowels.blend(time) { PEAKS.fetch(it).fetch(place) }
    end
    private_class_method :peak
  end

  private_constant :Vowel
end
