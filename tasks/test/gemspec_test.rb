# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# The gem is pure Ruby, and whoever installs it gets no other gem with it.
class GemspecTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  def test_installing_the_gem_installs_no_other_gem = assert_empty gemspec.runtime_dependencies

  def test_installing_the_gem_compiles_nothing = assert_empty gemspec.extensions

  private def gemspec = Gem::Specification.load(Dir.glob(File.join(ROOT, "*.gemspec")).first)
end
