# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Shake < Measured.define(:width, :speed, :after)
    def self.check(shake) = self === shake || raise(TypeError, "shake takes a Foley::Shake, not #{shake.inspect}")

    def initialize(width: 20.0, speed: 6.0, after: 0.3) = super
  end
end
