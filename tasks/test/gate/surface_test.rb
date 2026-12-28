# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "fileutils"
require "tmpdir"
require "gate/surface"

module Shop
  class Till
    FLOAT = 100
  end

  class Drawer
  end
  private_constant :Drawer
end

class SurfaceTest < Minitest::Test
  TILL = "module Shop\n  class Till\n    FLOAT: Integer\n  end\nend\n"

  def test_a_public_signature_of_each_public_constant_has_no_fault = assert_empty faults("till.rbs" => TILL)

  def test_a_private_class_in_a_public_signature_is_a_fault = assert_exposed("module Shop\n  class Drawer\n  end\nend\n")

  def test_a_constant_named_in_full_counts_too = assert_exposed("module Shop::Drawer\nend\n")

  def test_a_public_class_or_constant_without_a_public_signature_is_a_fault = assert_equal ["Shop::Till is public, and no signature outside sig/_internal/ declares it", "Shop::Till::FLOAT is public, and no signature outside sig/_internal/ declares it"], faults({})

  def test_what_declares_no_constant_of_the_namespace_is_passed_over = assert_empty faults("till.rbs" => TILL, "others.rbs" => "type pence = Integer\nclass Basket\nend\nmodule Shop\n  interface _Coin\n  end\n  type pence = Integer\nend\n")

  private def assert_exposed(drawer)
    found = faults("till.rbs" => TILL, "drawer.rbs" => drawer)

    assert_equal 1, found.size
    assert_match(/drawer\.rbs: Shop::Drawer is private/, found.first)
  end

  private def faults(signatures) = Dir.mktmpdir("gate-surface-") do |folder|
    files = signatures.map do |name, source|
      File.join(folder, name).tap { File.write(it, source) }
    end
    Gate::Surface.new(namespace: Shop, files:).faults
  end
end
