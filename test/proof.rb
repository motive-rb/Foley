# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "json"
require "open3"

# Each proof renders in a separate Ruby, so that several run at once.
#
# It compares WAVE files, since levels can differ in their last place from one
# system to another: each system's math library rounds a few results differently.
class Proof
  def initialize(source, *only)
    lib = File.expand_path("../lib", __dir__)
    @run = Thread.new { Open3.capture3(Gem.ruby, "-I", lib, File.join(__dir__, "proofs", "render.rb"), source, *only) }
  end

  def digests
    out, errors, status = @run.value
    raise "The proof failed: #{errors}" unless status.success?

    JSON.parse(out)
  end
end
