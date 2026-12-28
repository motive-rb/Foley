# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Memory
    attr_reader :inputs, :outputs

    def initialize
      @inputs = [0.0, 0.0]
      @outputs = [0.0, 0.0]
      @count = 0
    end

    def time(rate) = @count.fdiv(rate)

    def keep(input, output)
      @inputs = [input, @inputs.first]
      @outputs = [output, @outputs.first]
      @count += 1
      output
    end
  end

  private_constant :Memory
end
