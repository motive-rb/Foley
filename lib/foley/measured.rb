# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  module Measured
    def self.define(*members, but: []) = measuring(Data.define(*members), members - but)

    def self.measuring(data, measures)
      data.define_method(:initialize) { |**given| super(**Measured.convert(given, measures)) }
      data
    end
    private_class_method :measuring

    def self.as_is(data, **members)
      value = data.allocate
      Data.instance_method(:initialize).bind_call(value, **members)
      value
    end

    def self.convert(given, measures) = given.merge(given.slice(*measures).transform_values { of(it) })

    def self.of(given) = (Integer === given) ? given.to_f : all_of(given)

    def self.all_of(given) = (Hash === given) ? given.to_h { |time, value| [of(time), of(value)] } : listed(given)

    def self.listed(given) = (Array === given && given.any?(Integer)) ? given.map { of(it) } : given
    private_class_method :all_of, :listed
  end

  private_constant :Measured
end
