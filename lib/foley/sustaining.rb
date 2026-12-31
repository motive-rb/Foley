# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Sustaining
    def initialize(note, take)
      @note = note
      @take = take
      @notes = Automation.new { note.note(it) }
      @unison = Unison.new(players)
    end

    def call(index) = @unison.next(@take.time(index))

    private def players = seats.map.with_index(1) { |seat, number| player(seat, @take.varied(number)) }

    private def seats = @note.seats(chance(@take))

    private def player(seat, take)
      rendition = rendition(seat, chance(take))
      Player.new(rendition, seat.held(rendition, take.rate), breathing(rendition, take))
    end

    private def rendition(seat, chance) = Rendition.new(@notes, Stroke.new(@note, seat, chance), Touch.new(@note.shake, chance))

    private def breathing(rendition, take) = Breathing.new(ColoredNoise.white(@note, take, Breathing::BAND), rendition, @note.human)

    private def chance(take) = Chance.new(@note.human, take.stream(@note))
  end

  private_constant :Sustaining
end
