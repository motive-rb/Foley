<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to write a file for each strip

A video editor or a mixing engineer often wants the parts of a mix as separate files, which they call stems. This guide shows you how to write them so that they add up to your mix again.

## Turn every part up by the same amount

Each strip recorded alone sounds as it does in the mix, so the files add up to the whole. That's only true if you turn them all up or down alike. So measure the whole mix, and use that one factor for every file:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "foley"

kick = Foley::Kick.new(pitch: 48.0, sweep: 110.0, snap: 28.0, decay: 9.0, length: 0.5)
hat = Foley::Hat.new(decay: 70.0, length: 0.06)
pad = Foley::Pad.new(pitches: %w[A2 E3 A3].map { Foley.hertz(it) }, detune: 1.003, chorus: 0.3, attack: 0.3, release: 0.5, length: 2.0)
desk = Foley::Desk.new(seconds: 2.5, room: Foley::Room.new(feedback: 0.8, damping: 0.45, spread: 23, tail: 0.0, level: 0.2))
  .strip(:music, gain: 0.15, dips: 0.5, under: :kick)
  .strip(:hats, gain: 0.1)
  .play(:music, pad, at: 0.0)
4.times do |beat|
  desk = desk.play(:kick, kick, at: beat * 0.5).play(:hats, hat, at: (beat * 0.5) + 0.25, variation: beat)
end

take = Foley::Take.new(rate: 48_000, seed: 42)
peak = Foley::Level.of(desk.record(take), rate: 48_000).peak
factor = 10**((-1.0 - peak) / 20.0)

desk.strips.each_key do |name|
  clips = desk.only(name).record(take).map { it.scaled(factor) }
  File.binwrite("#{name}.wav", Foley::Wave.new(clips, rate: 48_000).encoded)
end
```
<!-- SPDX-SnippetEnd -->

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
# Wrong: each file is turned up by a different amount, and the balance is gone.
desk.strips.each_key do |name|
  File.binwrite("#{name}.wav", Foley::Wave.new(desk.only(name).record(take), rate: 48_000, peak: -1.0).encoded)
end
```
<!-- SPDX-SnippetEnd -->

All the files start at 0 and are as long as the mix, so whoever gets them can line them up without being told where anything goes.

## Decide what each file has in it

- **Echoes are in.** Each strip has its part of the room's echoes. To give the parts without a room, record `desk.with(room: nil).only(name)`.
- **Dips are in.** A strip that dips under another still does when it's alone. To leave that to the engineer, set the strip's `dips` to 0 first.
- **Several strips can share a file.** `desk.only(:kick, :hats)` is one mix of both.

## Say what they are

Tell whoever gets the files that they're [16-bit WAVE files](../reference/wave-files.md), how many samples a second they have, and that they add up to the mix with every fader at 0 decibels. If you [brought the mix to a loudness](reach-a-loudness.md) with [`Level#reaching`](https://foley.setdef.com/docs/latest/Foley/Level.html#method-i-reaching), the parts won't add up to that, because it turned the whole mix down around its peaks. Send the parts from before.
