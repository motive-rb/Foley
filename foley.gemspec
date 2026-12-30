# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

Gem::Specification.new do |spec|
  spec.name = "foley"
  spec.version = "0.10.2"
  spec.authors = ["setdef"]
  spec.summary = "Sounds made from scratch in pure Ruby: instruments, mixing, and WAVE files, the same samples for the same seed"
  spec.homepage = "https://github.com/motive-rb/Foley"
  spec.license = "AGPL-3.0-or-later"
  spec.required_ruby_version = ">= 4.0"
  spec.files = Dir["lib/**/*.rb", "sig/**/*.{rbs,yaml}", "README.md", "CHANGELOG.md", "LICENSE"]
  spec.metadata["rubygems_mfa_required"] = "true"
end
