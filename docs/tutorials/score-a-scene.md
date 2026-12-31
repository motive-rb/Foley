<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# Score a scene

In this tutorial we'll make the sound for a scene of eight seconds. It's a windy night. Somebody knocks three times, comes in, and shuts the door behind them. The door creaks, and slams at exactly 5 seconds. The wind is outside now, and they sigh.

Nothing in Foley is called a door. We'll build one out of simpler sounds, make some of them move, and land them on their cues. It takes about 60 lines.

This tutorial builds on [Make a beat](make-a-beat.md). If you get stuck, ask on [the forum](https://forum.setdef.com/c/motive). You need to have used a `Desk`, a `Take`, and a `Wave`, and to remember that a desk never changes, so you keep the one that `play` gives you.

## Start with noise

Make a folder called `scene`, and a file in it called `scene.rb`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "foley"

wind = Foley::Air.new(length: 8.0)

desk = Foley::Desk.new(seconds: 8.0)
desk = desk.play(:wind, wind, at: 0.0, gain: 0.1)

take = Foley::Take.new(rate: 48_000, seed: 7)
clips = desk.record(take)
File.binwrite("scene.wav", Foley::Wave.new(clips, rate: 48_000).encoded)
```
<!-- SPDX-SnippetEnd -->

Run it with `ruby scene.rb`, and play `scene.wav`. You hear a steady hiss, like a radio between stations. `Air` is noise, with every pitch in it at once, and that's what makes it useful: we can take away whatever isn't wind.

We left out the `peak` this time, so the file is as loud as the numbers make it. That's why the gain is only 0.1.

## Turn the noise into wind

A filter lets some pitches through and holds others back. Change the line that makes the `wind`, and turn it up in the line that plays it:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
wind = Foley::Air.new(length: 8.0).through(Foley::Filter.new(:bandpass, 450.0, 2.0))
```
<!-- SPDX-SnippetEnd -->

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
desk = desk.play(:wind, wind, at: 0.0, gain: 0.3)
```
<!-- SPDX-SnippetEnd -->

Run it. A `:bandpass` keeps what's around its pitch, here 450 hertz, and the hiss has become a whoosh. It's nearer to wind, but it never changes, so it could as well be a fan.

## Make the wind move

Real wind rises and falls. So the filter's pitch should too, and in Foley, a pitch doesn't have to be a number. It can be anything with an `at` method that takes a time in seconds and gives back a number.

Let's write one. Put this under the `require`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
Gusts = Data.define(:low, :high) do
  def at(time)
    swell = (Math.sin(time * 2.1) + Math.sin(time * 3.7) + 2) / 4
    low + ((high - low) * swell)
  end
end
```
<!-- SPDX-SnippetEnd -->

Its two sine waves drift in and out of step, so the gusts don't repeat. Now give one to the filter in place of the 450:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
wind = Foley::Air.new(length: 8.0).through(Foley::Filter.new(:bandpass, Gusts.new(low: 250.0, high: 700.0), 2.0))
```
<!-- SPDX-SnippetEnd -->

Run it, and listen for a few seconds. It's a windy night.

## Build a knock

When knuckles hit a door, two things happen. The door gives a low thud, and the knuckles make a short, sharp rap. We'll make each, and then put them together. Under the `wind`, add the thud:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
thud = Foley::Thump.new(pitch: 110.0, drop: 0.25, glide: 0.03, fall: 0.035, attack: 0.002, length: 0.2)
```
<!-- SPDX-SnippetEnd -->

Play it three times, with these lines after the one that plays the wind:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
[2.0, 2.3, 2.6].each_with_index do |time, index|
  desk = desk.play(:door, thud, at: time, gain: 0.3, variation: index)
end
```
<!-- SPDX-SnippetEnd -->

While we work on the door, let's hear it without the wind. `only` gives us a desk with just the strips that we name. Change the line that records:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
clips = desk.only(:door).record(take)
```
<!-- SPDX-SnippetEnd -->

Run it. Somebody is knocking on a mattress. Now add the rap, and lay one sound over the other. These go under the `thud`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
rap = Foley::Burst.new(filter: Foley::Filter.new(:bandpass, 850.0, 0.9), attack: 0.0004, fall: 0.01, length: 0.06)
knock = thud.over(rap.shaped(2.0))
```
<!-- SPDX-SnippetEnd -->

A `Burst` is a moment of noise through a filter, and `shaped(2.0)` makes it twice as loud. Change `thud` to `knock` in the line that plays it, and run it again. There's a hand on the door.

`knock` is a sound like any other. We could play it, filter it, or lay it over something else, and we never told Foley what a knock is.

## Make the door creak

A creak is a lot of tiny knocks. Wood sticks, slips, and sticks again, 35 times a second or more, and faster as the door picks up speed. So a creak has a pitch, a very low one, and it rises.

We need a number that goes in a straight line from one value to another. Put this under `Gusts`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
Ramp = Data.define(:from, :to, :start, :seconds) do
  def at(time) = from + ((to - from) * ((time - start) / seconds).clamp(0.0, 1.0))
end
```
<!-- SPDX-SnippetEnd -->

Now the creak and the slam, under the `knock`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
climb = Ramp.new(from: 35.0, to: 80.0, start: 0.0, seconds: 0.9)
hinge = Foley::Horn.new(pitch: climb, harmonics: [0.05] * 40, breath: 1.0, attack: 0.1, release: 0.05, length: 0.9)
creak = hinge.through(Foley::Filter.new(:bandpass, 900.0, 3.0))
slam = Foley::Thump.new(pitch: 90.0, drop: 0.4, glide: 0.05, fall: 0.12, attack: 0.002, length: 0.6)
  .over(Foley::Burst.new(filter: Foley::Filter.new(:lowpass, 900.0, 0.7), attack: 0.001, fall: 0.05, length: 0.4))
door = creak.followed_by(slam)
```
<!-- SPDX-SnippetEnd -->

A `Horn` holds a note for as long as you like, and the note doesn't have to be music. After the loop, play the door at 5 seconds:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
desk = desk.play(:door, door, at: 5.0, gain: 0.3)
```
<!-- SPDX-SnippetEnd -->

Run it. The door creaks and slams, but look at the player's clock when it does. The slam comes at 5.9 seconds, almost a second late.

## Land the slam on its cue

We asked for the door at 5 seconds, and that's when it starts to creak. What we care about is the slam. We could work out when to start, but then we'd have to do it again each time that the creak gets longer or shorter. Instead, let's say which moment of the door has to be on time. Change the line that makes the `door`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
door = creak.followed_by(slam).landing(hinge.length)
```
<!-- SPDX-SnippetEnd -->

Leave the `at: 5.0` as it is, and run it. The moment that lands is 0.9 seconds into the sound, as the hinge goes quiet and the door hits its frame. Foley starts the creak that much early, and the slam is at 5 seconds.

## Shut the wind out

Now bring the wind back. Change the line that records to what it was:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
clips = desk.record(take)
```
<!-- SPDX-SnippetEnd -->

From here on, the program takes ten seconds or so to run. Ruby has a compiler, YJIT, that halves that: run `ruby --yjit scene.rb`. If your Ruby was built without it and says `invalid option --yjit`, go on without it. The file is the same.

Something's wrong with the picture now. The door is shut, and the wind is as loud as ever. When a door shuts, the wind gets quieter, and it gets duller too, because wood holds back high sounds more than low ones.

We have a `Ramp`, which can do both. Before this, we gave moving numbers to a sound. A strip takes them too. Put this after the line that makes the `desk`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
desk = desk.strip(
  :wind,
  gain: Ramp.new(from: 1.0, to: 0.4, start: 5.0, seconds: 0.05),
  filter: Foley::Filter.new(:lowpass, Ramp.new(from: 8000.0, to: 400.0, start: 5.0, seconds: 0.05), 0.7),
)
```
<!-- SPDX-SnippetEnd -->

Run it. At the slam, the night goes quiet.

Notice [the two clocks](../explanation/time-and-cues.md#two-clocks). The creak's `Ramp` started at 0, when the creak did. The strip's starts at 5, because a strip has been there since the scene began.

## Let them sigh

Somebody is standing in that room. Give them a voice, under the `door`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
sigh = Foley::Mouth.new(pitch: { 0.0 => 165.0, 0.9 => 110.0 }, vowel: { 0.2 => :ah, 0.8 => :oo }, attack: 0.05, release: 0.3, length: 1.5)
```
<!-- SPDX-SnippetEnd -->

The pitch and the vowel each go along points in time: from 165 hertz down to 110, and from "ah" to "oo". Play the sigh a second after the slam, after the line that plays the door:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
desk = desk.play(:voice, sigh, at: 6.0, gain: 0.2)
```
<!-- SPDX-SnippetEnd -->

And give everybody a room to stand in, but for the wind, which is outside. Change the line that makes the `desk`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
room = Foley::Room.new(feedback: 0.85, damping: 0.5, spread: 23, tail: 0.0, level: 0.25)
desk = Foley::Desk.new(seconds: 8.0, room:)
```
<!-- SPDX-SnippetEnd -->

Then add a `share` of 0 to the wind's strip, under its `filter`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
  share: 0.0,
```
<!-- SPDX-SnippetEnd -->

Run it, and listen to the whole scene.

## Turn it up, once

The scene is quieter than other things that you play, because we've been careful with the gains. How much louder could it be? Let's measure it. Put this after the line that records:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
level = Foley::Level.of(clips, rate: 48_000)
puts "loudness #{level.loudness.round(1)} LUFS, peak #{level.peak.round(1)} dBTP"
```
<!-- SPDX-SnippetEnd -->

It prints:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
loudness -24.6 LUFS, peak -6.2 dBTP
```
<!-- SPDX-SnippetEnd -->

LUFS counts how loud it sounds as a whole, and dBTP how high its highest moment is. ([There's more to both](../explanation/loudness-and-peaks.md), when you want it.) For both, 0 is about as high as a file can go. Nothing in our scene gets within 6 decibels of the top, so there's room to turn the whole scene up by one amount, until its highest moment is at -1. Change the last line:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
File.binwrite("scene.wav", Foley::Wave.new(clips, rate: 48_000, peak: -1.0).encoded)
```
<!-- SPDX-SnippetEnd -->

## The whole program

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "foley"

Gusts = Data.define(:low, :high) do
  def at(time)
    swell = (Math.sin(time * 2.1) + Math.sin(time * 3.7) + 2) / 4
    low + ((high - low) * swell)
  end
end

Ramp = Data.define(:from, :to, :start, :seconds) do
  def at(time) = from + ((to - from) * ((time - start) / seconds).clamp(0.0, 1.0))
end

wind = Foley::Air.new(length: 8.0).through(Foley::Filter.new(:bandpass, Gusts.new(low: 250.0, high: 700.0), 2.0))
thud = Foley::Thump.new(pitch: 110.0, drop: 0.25, glide: 0.03, fall: 0.035, attack: 0.002, length: 0.2)
rap = Foley::Burst.new(filter: Foley::Filter.new(:bandpass, 850.0, 0.9), attack: 0.0004, fall: 0.01, length: 0.06)
knock = thud.over(rap.shaped(2.0))

climb = Ramp.new(from: 35.0, to: 80.0, start: 0.0, seconds: 0.9)
hinge = Foley::Horn.new(pitch: climb, harmonics: [0.05] * 40, breath: 1.0, attack: 0.1, release: 0.05, length: 0.9)
creak = hinge.through(Foley::Filter.new(:bandpass, 900.0, 3.0))
slam = Foley::Thump.new(pitch: 90.0, drop: 0.4, glide: 0.05, fall: 0.12, attack: 0.002, length: 0.6)
  .over(Foley::Burst.new(filter: Foley::Filter.new(:lowpass, 900.0, 0.7), attack: 0.001, fall: 0.05, length: 0.4))
door = creak.followed_by(slam).landing(hinge.length)
sigh = Foley::Mouth.new(pitch: { 0.0 => 165.0, 0.9 => 110.0 }, vowel: { 0.2 => :ah, 0.8 => :oo }, attack: 0.05, release: 0.3, length: 1.5)

room = Foley::Room.new(feedback: 0.85, damping: 0.5, spread: 23, tail: 0.0, level: 0.25)
desk = Foley::Desk.new(seconds: 8.0, room:)
desk = desk.strip(
  :wind,
  gain: Ramp.new(from: 1.0, to: 0.4, start: 5.0, seconds: 0.05),
  filter: Foley::Filter.new(:lowpass, Ramp.new(from: 8000.0, to: 400.0, start: 5.0, seconds: 0.05), 0.7),
  share: 0.0,
)
desk = desk.play(:wind, wind, at: 0.0, gain: 0.3)
[2.0, 2.3, 2.6].each_with_index do |time, index|
  desk = desk.play(:door, knock, at: time, gain: 0.3, variation: index)
end
desk = desk.play(:door, door, at: 5.0, gain: 0.3)
desk = desk.play(:voice, sigh, at: 6.0, gain: 0.2)

take = Foley::Take.new(rate: 48_000, seed: 7)
clips = desk.record(take)
level = Foley::Level.of(clips, rate: 48_000)
puts "loudness #{level.loudness.round(1)} LUFS, peak #{level.peak.round(1)} dBTP"
File.binwrite("scene.wav", Foley::Wave.new(clips, rate: 48_000, peak: -1.0).encoded)
```
<!-- SPDX-SnippetEnd -->

Listen to it with your eyes shut. There's a night, a door, and a person, and it's all noise, a few low notes, and some numbers that move.

You should now be comfortable building a sound out of others, moving a setting, and landing a sound on a cue. From here, go to the [how-to guides](../how-to/README.md), which start from a job that you have, such as [writing a tune](../how-to/write-a-tune.md), or [making a sound effect](../how-to/make-sound-effects.md) from a recipe.
