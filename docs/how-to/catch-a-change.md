<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to catch a change in a sound

You change one instrument, and want to be sure that the others are as they were. Or you update Foley, and want to know whether your sounds are different. This guide shows you how to write a test that fails when a sound isn't what it was.

## Compare the files

The same description, rate, and seed give [the same file](../reference/wave-files.md#what-stays-the-same), byte for byte, on every system. So keep a digest of each file, and compare:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "digest"
require "foley"

take = Foley::Take.new(rate: 48_000, seed: 42)
kick = Foley::Kick.new(pitch: 48.0, sweep: 110.0, snap: 28.0, decay: 9.0, length: 0.35)
file = Foley::Wave.new([Foley::Clip.record(kick, take)], rate: 48_000).encoded
Digest::SHA256.hexdigest(file)[0, 16] # => "3a62f346595489f4"
```
<!-- SPDX-SnippetEnd -->

In a project, make that a test. This one uses [Minitest](https://github.com/minitest/minitest). It needs a `sounds.json` beside it, with the digest that you expect for each name:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
# test/sounds_test.rb
require "digest"
require "foley"
require "json"
require "minitest/autorun"

class SoundsTest < Minitest::Test
  EXPECTED = JSON.parse(File.read(File.join(__dir__, "sounds.json")))
  SOUNDS = {
    "kick" => Foley::Kick.new(pitch: 48.0, sweep: 110.0, snap: 28.0, decay: 9.0, length: 0.35),
    "hat" => Foley::Hat.new(decay: 70.0, length: 0.06),
  }.freeze

  SOUNDS.each do |name, sound|
    define_method("test_#{name}_sounds_as_it_did") do
      clip = Foley::Clip.record(sound, Foley::Take.new(rate: 48_000, seed: 42))
      file = Foley::Wave.new([clip], rate: 48_000).encoded

      assert_equal EXPECTED.fetch(name), Digest::SHA256.hexdigest(file)
    end
  end
end
```
<!-- SPDX-SnippetEnd -->

When you change a sound on purpose, listen to it, and then put its new digest in `sounds.json`.

> [!WARNING]
> Compare files, and not the `levels` of clips. Those are Floats, whose last digit can differ between two systems. Rounded to the 16 bits of a file, they're the same.

## Find what changed in a mix

The digest of a whole mix changes when anything in it does. Take a digest of each strip as well, and you can see which part it was:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
desk = Foley::Desk.new(seconds: 1.0)
  .play(:kick, kick, at: 0.0)
  .play(:hats, Foley::Hat.new(decay: 70.0, length: 0.06), at: 0.5)

digests = desk.strips.keys.to_h do |name|
  [name, Digest::SHA256.hexdigest(Foley::Wave.new(desk.only(name).record(take), rate: 48_000).encoded)[0, 8]]
end
digests.keys # => [:kick, :hats]
```
<!-- SPDX-SnippetEnd -->

A change to the kick leaves the digest of the hats alone.

## Compare without rendering

[Descriptions are values](../explanation/descriptions-and-takes.md), so you can compare them with `==`. That's immediate, and it shows what somebody changed in the code:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
changed = desk.play(:hats, Foley::Hat.new(decay: 70.0, length: 0.06), at: 0.75, variation: 1)
changed == desk # => false
(changed.plays - desk.plays).map(&:at) # => [0.75]
changed.only(:kick) == desk.only(:kick) # => true
```
<!-- SPDX-SnippetEnd -->

It can't show that a new version of Foley renders the same description differently. Only the files can.

## When Foley changes a sound

A new version can change how an instrument sounds. [The changelog](../../CHANGELOG.md) says which, and how to keep the old sound where there's a way. `Gemfile.lock` keeps your project on one version until you run `bundle update foley`, so commit it, update on purpose, and listen to each sound whose test fails.
