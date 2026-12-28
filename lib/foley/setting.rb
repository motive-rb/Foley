# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  module Setting
    def self.check(**settings) = settings.each { |name, setting| Numeric === setting || Duck.answers?(setting, :at) || raise(TypeError, "#{name} takes a number or anything that answers at(time), not #{Duck.shown(setting)}") }

    def self.moves?(setting) = !(Numeric === setting)

    def self.at(setting, time)
      # Numeric says whether the setting is a number, since one that moves may
      # answer nothing but at.
      return setting.at(time) unless Numeric === setting

      setting #: Float
    end
  end
end
