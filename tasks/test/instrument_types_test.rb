# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "fileutils"
require "open3"
require "tmpdir"
require_relative "../lib/gate/signatures"

# What a type checker says of an instrument that someone else writes: Steep
# checks a project of theirs, which sees only the gem's public signatures.
class InstrumentTypesTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  STEEPFILE = <<~RUBY
    target(:tunes) do
      signature "sig"
      check "tune.rb"
      library "digest"
    end
  RUBY

  # Trumpet and Shaker are instruments. Mute has no level, and Wordy's isn't a
  # number.
  SIGNATURES = <<~RBS
    class Trumpet
      def length: () -> Float
      def level: (Float time) -> Float
    end

    class Shaker
      def length: () -> Float
      def level: (Float time, Float drawn) -> Float
      def source: () -> singleton(Foley::Hiss)
    end

    class Click
      def voice: (Foley::Take take) -> Foley::Voice
    end

    class Mute
      def length: () -> Float
    end

    class Wordy
      def length: () -> Float
      def level: (Float time) -> String
    end
  RBS

  # Each way to give Foley a sound.
  USES = [
    "Foley::Desk.new(seconds: 1.0).play(:tune, %s, at: 0.0)",
    "Foley::Clip.record(%s, Foley::Take.new(rate: 48_000, seed: 1))",
    "Foley::Air.new(length: 1.0).over(%s)",
    "Foley::Air.new(length: 1.0).followed_by(%s)",
    "Foley::Sound.of(%s).varied(1)",
  ].freeze

  def test_a_class_is_refused_wherever_it_is_played_only_when_it_lacks_what_an_instrument_has
    names = %w[Trumpet Shaker Click Mute Wordy]
    refused = refusals(names.product(USES).map { |name, use| format(use, "#{name}.new") })

    assert_equal %w[Mute Wordy].product(USES).map { |name, use| format(use, "#{name}.new") }, refused
  end

  # The lines at which Steep finds an argument of the wrong type.
  private def refusals(lines) = Dir.mktmpdir("instrument-types-") do |project|
    write(project, lines)
    report, = Open3.capture2e(Gem.ruby, "-S", "steep", "check", "--jobs=1", chdir: project)

    report.scan(/^tune\.rb:(\d+):\d+: \[error\] Cannot pass a value of type/).map { |(line)| lines.fetch(Integer(line, 10) - 1) }
  end

  private def write(project, lines)
    Gate::Signatures.new(root: ROOT, folder: "sig").public_files.each { copy(it, project) }
    { "Steepfile" => STEEPFILE, "sig/tune.rbs" => SIGNATURES, "tune.rb" => lines.join("\n") }.each { |name, text| File.write(File.join(project, name), text) }
  end

  private def copy(file, project)
    target = File.join(project, file)
    FileUtils.mkdir_p(File.dirname(target))
    FileUtils.cp(File.join(ROOT, file), target)
  end
end
