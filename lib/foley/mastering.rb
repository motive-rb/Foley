# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Mastering
    def initialize(master, rate, size)
      @drive = master.drive
      @fade_in = (master.fade_in * rate).to_f
      @fade_out = (master.fade_out * rate).to_f
      @size = size
    end

    def call(level, index) = Math.tanh(level * rising(index) * falling(index) * @drive)

    private def rising(index) = Curve.rise(index.to_f, @fade_in)

    private def falling(index) = Curve.rise((@size - index).to_f, @fade_out)
  end

  private_constant :Mastering
end
