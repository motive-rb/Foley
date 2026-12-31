# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Offered
    def initialize(object) = @object = object

    def sound
      return voiced if has?(:voice)
      return Played.new(@object, clock) if has?(:length, :level)

      raise TypeError, refusal
    end

    private def refusal
      return "#{@object.inspect} isn't a sound, which is anything with a voice(take), or with a length and a level(time)" unless clips?

      "an Array of clips (#{@object.size}, of up to #{@object.map(&:size).max} samples) isn't a sound: play each, or mix them with Foley::Clip.mix"
    end

    private def clips? = Array === @object && !@object.empty? && @object.all?(Clip)

    private def voiced = (Sound === @object) ? @object : Voiced.new(@object)

    private def clock = has?(:source) ? NoisyClock : Clock

    private def has?(*methods)
      methods.each { @object.public_method(it) }
      true
    rescue NameError
      false
    end
  end

  private_constant :Offered
end
