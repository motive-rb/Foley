# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "json"
require "open3"

# One source's sounds, rendered with Foley in a separate Ruby, which runs with
# YJIT, so that the proofs take seconds rather than minutes, and run at once.
# The Ruby starts when the proof is made, as each proof's file loads, and
# #digests waits for it.
#
# A proof compares only the samples of finished sound files, which are the
# same on every system, so one recording serves them all. It compares nothing
# finer, such as a clip's levels, which can differ in their last place from one
# system to another, since each system's math library rounds a few results
# differently. To record new digests after a change that the changelog tells
# of, run test/proofs/render.rb.
class Proof
  # The proof of +source+'s sounds, or of only those named.
  def initialize(source, *only)
    lib = File.expand_path("../lib", __dir__)
    @run = Thread.new { Open3.capture3(Gem.ruby, "-I", lib, File.join(__dir__, "proofs", "render.rb"), source, *only) }
  end

  # The SHA-256 of each sound, by name.
  def digests
    out, errors, status = @run.value
    raise "The proof failed: #{errors}" unless status.success?

    JSON.parse(out)
  end
end
