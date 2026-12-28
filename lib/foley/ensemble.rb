# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Ensemble
    def initialize(voices) = @voices = voices

    def voice = waiting.reduce { |together, voice| together.over(voice) }

    private def waiting = @voices.map { it.delayed(it.extent.start(cue)) }

    private def cue = @voices.map { it.lead.to_i }.max
  end

  private_constant :Ensemble
end
