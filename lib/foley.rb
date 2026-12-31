# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

%w[abridged changed choice rule decibels measured setting automation ride movable take extent voice sound ensemble layers sequence delayed backward filtered shaped varied landing instrument sustained played voiced offered fade clip fader channel sides dip dips strip sidechain play mix desk strip_recording recording solo pcm wave tone curve clock noise air partial kick hit hat crash bass pluck twang twanging finger harmonics series resonance soundboard pad note_name bell ringing ringer master mastering filter sweep tuning biquad burst thump horn mouth slide swish scrape metal room reverberator sliding swishing scraping thumping shake points vowel peak tract flap throat growl chance wander turning widening shaking scoop unsteadiness onset ending stroke stirring touch rendition breathing player sustaining section seat lateness unison held open_air note sines filtered_noise strike gains memory delay comb allpass mixdown stretch chain cutoff weighting energy span gate meter hex lanes interpolation place crests passage true_peak level fourier band spectrum cents pitch loudest rms follower amount trim highs outline envelope limiter search press tries loudening].each { require_relative "foley/#{it}" }

module Foley
  def self.hertz(note) = 440.0 * (2 ** ((NoteName.midi(note) - 69) / 12.0)) #: Float

  def self.cents(clip, from:, **heard)
    Numeric === from || raise(TypeError, "from takes a number of hertz, not #{from.inspect}")

    Pitch.new(clip, **heard).cents(from * 1.0)
  end
end
