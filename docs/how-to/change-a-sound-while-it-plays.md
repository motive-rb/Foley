<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to change a sound while it plays

This guide shows you how to fade a sound in or out, move it from left to right, open a filter, and bend a pitch.

In Foley, a setting that can move takes a number, or an object with an `at` method. Foley asks it for the number at each time. So the job is always the same: make an object that has a number for each time, and give it to the setting. The reference lists [every setting that can move](../reference/settings-that-move.md).

## Make something that moves

For most jobs, use a tween from [DopeSheet](https://github.com/motive-rb/DopeSheet), a gem for timing. Install it with `gem install dope_sheet`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "foley"
require "dope_sheet"

rising = DopeSheet::Tween.new(from: 0.0, to: 1.0, duration: 2.0)
rising.at(0.5) # => 0.25
```
<!-- SPDX-SnippetEnd -->

Without another gem, write a class. A `Data` class is best, because two desks with equal settings are then equal:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
Pulse = Data.define(:middle, :reach, :per_second) do
  def at(time) = middle + (reach * Math.sin(2 * Math::PI * per_second * time))
end
```
<!-- SPDX-SnippetEnd -->

The time is in seconds, and the number can be an Integer or a Float.

## Fade a sound in or out

Multiply its level, with `shaped`. `DopeSheet::Fade` does both ends at once:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
hush = Foley::Air.new(length: 6.0).through(Foley::Filter.new(:lowpass, 500.0, 0.7))
fade = DopeSheet::Fade.new(start: 0.0, finish: 6.0, fade_in: 1.0, fade_out: 2.0)
wind = hush.shaped(fade)
```
<!-- SPDX-SnippetEnd -->

To fade out a clip, call `faded` on it. A mix is two clips, a left and a right, so fade both:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
take = Foley::Take.new(rate: 48_000, seed: 42)
mix = Foley::Desk.new(seconds: 6.0).play(:wind, hush, at: 0.0, gain: 0.5)
clips = mix.record(take).map { it.faded(2.0, take) }
```
<!-- SPDX-SnippetEnd -->

To fade a mix in as well, shape each clip, and record it again:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
clips = mix.record(take).map { Foley::Clip.record(it.shaped(fade), take) }
```
<!-- SPDX-SnippetEnd -->

A [`Master`](https://foley.setdef.com/docs/latest/Foley/Master.html) has a `fade_in` and a `fade_out` too, but it's more than a fade. It bends every level so that none passes full scale, so even with a `drive` of 1, a level of 0.9 comes out as 0.72.

To stop a mix dead, echoes and all, give the desk a `stop`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
cut = mix.with(stop: 3.5)
```
<!-- SPDX-SnippetEnd -->

## Move a sound across

A play's `pan` goes from -1 on the left to 1 on the right. Give it a tween that lasts as long as the sound:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
crossing = DopeSheet::Tween.new(from: -1.0, to: 1.0, duration: 1.5)
engine = Foley::Horn.new(pitch: 60.0, harmonics: [0.05] * 40, breath: 1.0, attack: 0.3, release: 0.3, length: 1.5)
desk = Foley::Desk.new(seconds: 8.0).play(:cars, engine, at: 3.0, pan: crossing)
```
<!-- SPDX-SnippetEnd -->

## Open or close a filter

Both the `pitch` and the `q` of a [`Filter`](https://foley.setdef.com/docs/latest/Foley/Filter.html) can move. People hear pitch in steps that multiply, so ease the sweep in, or most of it seems to happen at the start:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
opening = DopeSheet::Tween.new(from: 300.0, to: 4200.0, duration: 1.2, ease: :in_quad)
swept = hush.through(Foley::Filter.new(:lowpass, opening, 2.0))
```
<!-- SPDX-SnippetEnd -->

## Bend a pitch

A [`Horn`](https://foley.setdef.com/docs/latest/Foley/Horn.html) takes a `pitch` that moves, and so does a [`Mouth`](https://foley.setdef.com/docs/latest/Foley/Mouth.html). A `Horn`'s `breath` can move too, which makes a note swell and get brighter:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
bend = DopeSheet::Tween.new(from: 220.0, to: 330.0, start: 0.5, duration: 0.3, ease: :smooth)
swell = Pulse.new(middle: 0.6, reach: 0.3, per_second: 0.5)
horn = Foley::Horn.new(pitch: bend, harmonics: [0.5, 0.4, 0.25, 0.15], breath: swell, attack: 0.05, release: 0.2, length: 2.0)
```
<!-- SPDX-SnippetEnd -->

The other instruments' pitches are numbers. For a beep that glides, use a [`Tone`](https://foley.setdef.com/docs/latest/Foley/Tone.html), which has a `from` and a `to`.

## Move a whole strip

A strip's `gain`, `filter`, `share`, and `dips` move by the time of the mix, not of any sound on it. This turns the wind down for good at 4 seconds:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
desk = desk
  .play(:wind, wind, at: 0.0, gain: 0.5)
  .strip(:wind, gain: DopeSheet::Tween.new(from: 1.0, to: 0.3, start: 4.0, duration: 0.5))
```
<!-- SPDX-SnippetEnd -->

[The two clocks](../explanation/time-and-cues.md#two-clocks) are easy to confuse. In a play or a sound, time 0 is when the sound starts. In a strip, it's when the mix does.

## Let one sound move another

[`Clip#following`](https://foley.setdef.com/docs/latest/Foley/Clip.html#method-i-following) makes a setting out of how loud a clip is. The same can [turn music down under a voice](make-way-for-a-sound.md#follow-a-voice). Here, thunder opens the filter on the wind:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
thunder = Foley::Air.new(length: 3.0).through(Foley::Filter.new(:lowpass, 120.0, 0.7)).shaped(DopeSheet::Fade.new(start: 0.0, finish: 3.0, fade_in: 0.05, fade_out: 2.9))
loudness = Foley::Clip.record(thunder, take).scaled(4.0).following(over: 0.1, rate: 48_000)
stirred = hush.through(Foley::Filter.new(:lowpass, loudness.between(300.0, 3000.0), 0.7))
```
<!-- SPDX-SnippetEnd -->

`between` says what silence and full scale stand for. Few sounds get near full scale, so the clip is scaled up first to move the filter further.

## If it isn't smooth

Foley asks for a number 200 times a second, and moves in a straight line from each to the next. A jump takes 5 milliseconds, which keeps it from clicking. Something that swings more than about 50 times a second is lost between two questions. For that, [write an instrument](write-an-instrument.md), whose level can change at each sample.
