# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  module Setting
    def self.check(**settings) = settings.each do |name, setting|
      setting.public_method(:at) unless Numeric === setting
    rescue NameError
      raise TypeError, "#{name} takes a number or anything that answers at(time), not #{setting.inspect}"
    end

    def self.moves?(setting) = !(Numeric === setting)

    def self.at(setting, time)
      return setting.at(time) * 1.0 unless Numeric === setting

      setting #: Float
    end
  end

  private_constant :Setting
end
