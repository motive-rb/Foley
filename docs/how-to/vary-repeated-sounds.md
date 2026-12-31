<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to vary repeated sounds

Play one footstep ten times, and nobody hears somebody walking. This guide shows you how to make repeated sounds differ, and still get [the same file each time](../explanation/seeds-and-variations.md) that you render.

## Give each play a variation

A sound with noise in it, or with a player in it, takes a `variation`: any whole number. Each number gives the sound other noise, or another way of being played.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "foley"

take = Foley::Take.new(rate: 48_000, seed: 42)
hat = Foley::Hat.new(decay: 70.0, length: 0.06)

desk = Foley::Desk.new(seconds: 2.5)
16.times do |index|
  desk = desk.play(:hats, hat, at: index * 0.125, gain: 0.2, variation: index)
end
```
<!-- SPDX-SnippetEnd -->

That's all it takes for a [`Hat`](https://foley.setdef.com/docs/latest/Foley/Hat.html), [`Hit`](https://foley.setdef.com/docs/latest/Foley/Hit.html), [`Crash`](https://foley.setdef.com/docs/latest/Foley/Crash.html), [`Burst`](https://foley.setdef.com/docs/latest/Foley/Burst.html), [`Puff`](https://foley.setdef.com/docs/latest/Foley/Puff.html), [`Slide`](https://foley.setdef.com/docs/latest/Foley/Slide.html), [`Swish`](https://foley.setdef.com/docs/latest/Foley/Swish.html), [`Scrape`](https://foley.setdef.com/docs/latest/Foley/Scrape.html), [`Air`](https://foley.setdef.com/docs/latest/Foley/Air.html), [`Twang`](https://foley.setdef.com/docs/latest/Foley/Twang.html), [`Horn`](https://foley.setdef.com/docs/latest/Foley/Horn.html), or [`Mouth`](https://foley.setdef.com/docs/latest/Foley/Mouth.html), and for any sound made of them.

It does nothing for a [`Kick`](https://foley.setdef.com/docs/latest/Foley/Kick.html), [`Thump`](https://foley.setdef.com/docs/latest/Foley/Thump.html), [`Bass`](https://foley.setdef.com/docs/latest/Foley/Bass.html), [`Pluck`](https://foley.setdef.com/docs/latest/Foley/Pluck.html), [`Pad`](https://foley.setdef.com/docs/latest/Foley/Pad.html), [`Bell`](https://foley.setdef.com/docs/latest/Foley/Bell.html), or [`Metal`](https://foley.setdef.com/docs/latest/Foley/Metal.html), or for a [`Tone`](https://foley.setdef.com/docs/latest/Foley/Tone.html) that isn't `:noise`. It does nothing for a `Mouth` with a `human` of 0 either, or for such a `Horn` with one player. There's nothing left to chance in those. Move their settings instead.

## Move the settings a little

No two footsteps have the same weight or fall exactly on time. Draw a small change for each play:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
heel = Foley::Thump.new(pitch: 85.0, drop: 0.4, glide: 0.02, fall: 0.03, attack: 0.002, length: 0.15)
sole = Foley::Burst.new(filter: Foley::Filter.new(:lowpass, 1200.0, 0.7), attack: 0.002, fall: 0.02, length: 0.12)

walk = Foley::Desk.new(seconds: 6.0)
(1..10).each do |step|
  chance = take.varied(step).random
  sound = heel.with(pitch: 85.0 * chance.rand(0.9..1.1)).over(sole.delayed(chance.rand(0.02..0.04)))
  walk = walk.play(:steps, sound, at: (step * 0.52) + chance.rand(-0.02..0.02), gain: chance.rand(0.4..0.6), variation: step)
end
```
<!-- SPDX-SnippetEnd -->

`take.varied(step).random` gives each step random numbers that depend on the seed and the step, and on nothing else.

> [!WARNING]
> Don't draw from `take.random` in a loop that you'll edit. Each draw uses up a number, so one more step at the start gives every later step other numbers, and the whole walk changes. And don't use Ruby's `rand`, which gives other numbers each time that the program runs.

How far to move a setting depends on what repeats. For something that people hear as the same thing again, start with 10% of its pitch, a third of its gain, and 20 milliseconds.

## Give a melody a player

A `Horn` and a `Mouth` are played by somebody unless you say otherwise. Each note starts a little flat, finds its pitch, and wanders. How it wanders depends on the variation, so give each note another:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
horn = Foley::Horn.new(pitch: 220.0, harmonics: [0.5, 0.4, 0.25, 0.15], breath: 0.7, attack: 0.05, release: 0.1, length: 0.5)
tune = Foley::Desk.new(seconds: 2.5)
%w[A3 C4 D4 E4].each_with_index do |note, index|
  tune = tune.play(:horn, horn.with(pitch: Foley.hertz(note)), at: index * 0.5, gain: 0.4, variation: index)
end
```
<!-- SPDX-SnippetEnd -->

- **For a looser player,** raise `human`: 2 strays twice as far.
- **For a longer note with vibrato,** add a `shake`, as in `horn.with(length: 2.0, shake: Foley::Shake.new(width: 25.0))`.
- **For a section,** set `players`: `horn.with(players: 5)` is five people, who start, stop, and stray apart.
- **For an organ or a machine,** set `human` to 0.

## Vary the parts of one sound

Two sounds of the same class have the same noise, so a layer of two equal bursts is one burst, twice as loud. Call `varied` on one of them:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
burst = Foley::Burst.new(filter: Foley::Filter.new(:bandpass, 1500.0, 1.0), attack: 0.001, fall: 0.02, length: 0.1)

# Wrong: one burst, twice as loud.
burst.over(burst)

burst.over(burst.varied(1))
```
<!-- SPDX-SnippetEnd -->

Do this when their settings differ, too. A low burst and a high one still have the same noise under their filters, so they rise and fall as one.
