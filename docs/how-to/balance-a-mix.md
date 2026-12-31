<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to balance a mix

This guide shows you how to set how loud each part of a mix is, and where it is between left and right, with your ears first and numbers to check them.

The examples use this mix of drums, a bass, and a tune:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "foley"

kick = Foley::Kick.new(pitch: 48.0, sweep: 110.0, snap: 28.0, decay: 9.0, length: 0.5)
hat = Foley::Hat.new(decay: 70.0, length: 0.06)
bass = Foley::Bass.new(pitch: Foley.hertz("E2"), overtone: Foley::Partial.new(2, 0.35), attack: 0.01, decay: 2.2, release: 0.03, length: 0.45)
string = Foley::Twang.new(pitch: 440.0, bright: 0.7, place: 0.2, ring: 0.5, length: 1.0)

desk = Foley::Desk.new(seconds: 3.0)
4.times do |beat|
  desk = desk
    .play(:kick, kick, at: beat * 0.5)
    .play(:hats, hat, at: (beat * 0.5) + 0.25, variation: beat)
    .play(:bass, bass, at: beat * 0.5)
    .play(:tune, string.with(pitch: Foley.hertz(%w[E4 G4 A4 B4][beat])), at: beat * 0.5, variation: beat)
end
take = Foley::Take.new(rate: 48_000, seed: 42)
```
<!-- SPDX-SnippetEnd -->

## Give each part a strip

Put everything that you'd turn up or down together on one strip. All the hats belong on one, and so do all the steps of one person. Then a single number moves them all.

## Set the gains

1. Choose what matters most, such as the voice, the tune, or the kick. Set its strip's `gain` to about 0.7, and leave it there.
2. Bring in the others one by one, the most important first. Start each at a gain of 0, and raise it until it's where you want it.
3. Listen to the whole mix very quietly. Whatever you can still hear is what leads. If that isn't what should, change it.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
desk = desk
  .strip(:tune, gain: 0.7)
  .strip(:kick, gain: 0.5)
  .strip(:bass, gain: 0.2)
  .strip(:hats, gain: 0.1)
```
<!-- SPDX-SnippetEnd -->

A gain multiplies, so 0.5 is half the level, which is [6 decibels](../reference/units.md#level) quieter. To think in decibels, convert them:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
def decibels(number) = 10**(number / 20.0)

decibels(-6).round(2) # => 0.5
```
<!-- SPDX-SnippetEnd -->

> [!WARNING]
> `strip` puts a strip on the desk when there's none by that name. So with a misspelled name, or a String where the plays have a Symbol, you hear no change and don't get an error. When a gain seems to do nothing, look at the strips:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
desk.strips.keys # => [:kick, :hats, :bass, :tune]
```
<!-- SPDX-SnippetEnd -->

## Listen to one part

`only` gives you a desk with the strips that you name. They sound exactly as they do in the mix, with their dips and their echoes:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
rhythm = desk.only(:kick, :hats)
File.binwrite("rhythm.wav", Foley::Wave.new(rhythm.record(take), rate: 48_000).encoded)
```
<!-- SPDX-SnippetEnd -->

To hand such files to somebody else, see [how to write a file for each strip](write-a-file-for-each-strip.md).

Leave out the `peak` here. With it, each file is turned up to the same height, and you can't compare them.

## Place the parts

Set the `pan` of each play, from -1 on the left to 1 on the right.

- **Keep low sounds, and whatever leads, in the middle.** A kick or a bass on one side makes the whole mix lean.
- **Spread the rest,** in pairs that balance each other: hats at 0.3, and something else high at -0.3.
- **Give a crowd a place each.** Ten footsteps in ten places are ten people.

A pan keeps the power of a sound, so moving it doesn't change how loud it seems. All the way to one side, it's 3 decibels louder on that side than it was in the middle.

## Measure the parts

Ears get tired, and every pair of headphones makes some pitches louder than others, so check with numbers. This prints how loud each strip is, in [LUFS](../explanation/loudness-and-peaks.md#loudness), where 1 less is 1 decibel quieter:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
desk.strips.each_key do |name|
  level = Foley::Level.of(desk.only(name).record(take), rate: 48_000)
  puts format("%-5s %6.1f LUFS  %6.1f on a small speaker", name, level.loudness, level.above(200.0).loudness)
end
```
<!-- SPDX-SnippetEnd -->

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
kick   -18.2 LUFS   -36.7 on a small speaker
hats   -33.0 LUFS   -33.0 on a small speaker
bass   -20.3 LUFS   -42.2 on a small speaker
tune   -19.5 LUFS   -19.5 on a small speaker
```
<!-- SPDX-SnippetEnd -->

The last column leaves out what's below 200 hertz, as a phone's speaker does. The kick and the bass all but vanish there. If your listeners have phones, give a low part some higher tones: an `overtone` at 4 times the pitch of the bass instead of 2, or a [`Burst`](https://foley.setdef.com/docs/latest/Foley/Burst.html) with the kick.

## Check it in one channel

Many speakers play both sides as one. Hear what they play:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
clips = desk.record(take)
mono = Foley::Clip.mix(clips, take).scaled(0.5)
File.binwrite("mono.wav", Foley::Wave.new([mono], rate: 48_000).encoded)
```
<!-- SPDX-SnippetEnd -->

If something disappears, its two sides cancel each other out. That can't happen with a pan. It can in a recording, or in echoes, so move that part to the middle or give it a smaller [`share` of the room](put-a-mix-in-a-room.md#set-how-much-there-is).
