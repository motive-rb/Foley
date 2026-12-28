# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Gains < Measured.define(:forward, :backward)
    def scaled(factor) = with(forward: forward.map { it * factor })

    def over(gains) = with(forward: forward.zip(gains.forward).map(&:sum))

    def response(input, memory) = fed(input, memory.inputs) - echo(0, memory) - echo(1, memory)

    private def fed(input, inputs) = current(input) + prior(1, inputs) + prior(2, inputs)

    private def current(input) = forward.fetch(0) * input

    private def prior(tap, inputs) = forward.fetch(tap) * inputs.fetch(tap - 1)

    private def echo(tap, memory) = backward.fetch(tap) * memory.outputs.fetch(tap)
  end
end
