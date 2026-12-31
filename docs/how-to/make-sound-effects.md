<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to make common sound effects

This guide has a recipe for each of the effects that people ask for most. Start from the nearest one, and change its numbers until it's yours.

Every recipe needs this setup, and nothing from the other recipes. It writes a sound to a file in one channel, and has two settings that move:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "foley"

TAKE = Foley::Take.new(rate: 48_000, seed: 42)

def write(name, sound)
  clip = Foley::Clip.record(sound, TAKE)
  File.binwrite("#{name}.wav", Foley::Wave.new([clip], rate: TAKE.rate, peak: -3.0).encoded)
end

def filter(kind, pitch, q = 0.7) = Foley::Filter.new(kind, pitch, q)

# A pitch that climbs, or falls, from one number to another.
Climb = Data.define(:from, :to, :seconds) do
  def at(time) = from + ((to - from) * (time / seconds).clamp(0.0, 1.0))
end

# A level that rises over the first second, and falls over the last.
Edges = Data.define(:length) do
  def at(time) = [time, length - time].min.clamp(0.0, 1.0)
end
```
<!-- SPDX-SnippetEnd -->

The `peak` brings each file to the same height, however loud the recipe is by itself. On a desk, [set the `gain`](balance-a-mix.md#set-the-gains) of each play by ear.

## Buttons, coins, and lasers

**A key, and a heavier key,** such as Enter. Each is a tick of noise with a tone in it:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
key = Foley::Hit.new(noise: 0.6, pitch: 3200.0, tone: 1.0, decay: 260.0, length: 0.025)
enter = Foley::Hit.new(noise: 0.5, pitch: 900.0, tone: 1.0, decay: 120.0, length: 0.05)
write("key", key)
write("enter", enter)
```
<!-- SPDX-SnippetEnd -->

**A coin.** Two notes of a square wave, the second one higher and longer:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
def beep(note, length) = Foley::Tone.new(wave: :square, from: Foley.hertz(note), to: Foley.hertz(note), length:, attack: 0.002)

write("coin", beep("B5", 0.08).followed_by(beep("E6", 0.4)))
```
<!-- SPDX-SnippetEnd -->

**A mistake.** The same buzz twice:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
buzz = Foley::Tone.new(wave: :square, from: 110.0, to: 110.0, length: 0.14, attack: 0.002)
write("mistake", buzz.followed_by(buzz.delayed(0.04)))
```
<!-- SPDX-SnippetEnd -->

**A laser, and a jump.** The pitch glides down for one, and up for the other:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
write("laser", Foley::Tone.new(wave: :square, from: 1800.0, to: 150.0, length: 0.25, attack: 0.001))
write("jump", Foley::Tone.new(wave: :square, from: 200.0, to: 700.0, length: 0.2, attack: 0.005))
```
<!-- SPDX-SnippetEnd -->

**A notification.** Two notes of a chime:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
partials = [Foley::Partial.new(1.0, 0.5), Foley::Partial.new(2.76, 0.2), Foley::Partial.new(5.4, 0.08)]
chime = Foley::Bell.new(pitch: Foley.hertz("D5"), partials:, ring: 0.7, damping: 0.0, attack: 0.004, length: 3.5)
write("notification", chime.over(chime.with(pitch: Foley.hertz("A5")).delayed(0.12)))
```
<!-- SPDX-SnippetEnd -->

## Doors, steps, and things set down

**A knock.** A low thud from the door, and a rap from the knuckles:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
thud = Foley::Thump.new(pitch: 110.0, drop: 0.25, glide: 0.03, fall: 0.035, attack: 0.002, length: 0.2)
rap = Foley::Burst.new(filter: filter(:bandpass, 850.0, 0.9), attack: 0.0004, fall: 0.01, length: 0.06)
knock = thud.over(rap.shaped(2.0))
write("knock", knock.over(knock.varied(1).delayed(0.22)).over(knock.varied(2).delayed(0.44)))
```
<!-- SPDX-SnippetEnd -->

**A creak.** Dozens of tiny knocks a second, faster and faster:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
hinge = Foley::Horn.new(pitch: Climb.new(from: 35.0, to: 80.0, seconds: 0.9), harmonics: [0.05] * 40, breath: 1.0, attack: 0.1, release: 0.05, length: 0.9)
write("creak", hinge.through(filter(:bandpass, 900.0, 3.0)))
```
<!-- SPDX-SnippetEnd -->

**A step,** on boards and on gravel:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
heel = Foley::Thump.new(pitch: 85.0, drop: 0.4, glide: 0.02, fall: 0.03, attack: 0.002, length: 0.15)
sole = Foley::Burst.new(filter: filter(:lowpass, 1200.0), attack: 0.002, fall: 0.02, length: 0.12)
gravel = Foley::Slide.new(band: filter(:bandpass, 2400.0), sheen: filter(:highpass, 6000.0), grain: filter(:lowpass, 90.0), shimmer: 0.4, roughness: 9.0, length: 0.2)
write("step-boards", heel.over(sole.delayed(0.03)))
write("step-gravel", heel.shaped(0.3).over(gravel))
```
<!-- SPDX-SnippetEnd -->

**Paper, or a card on a cloth:**

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
paper = Foley::Slide.new(band: filter(:bandpass, 1700.0, 0.6), sheen: filter(:highpass, 6000.0), grain: filter(:lowpass, 40.0), shimmer: 0.12, roughness: 6.0, length: 0.3)
write("paper", paper)
```
<!-- SPDX-SnippetEnd -->

## Things that move fast

**A whoosh, and a slower, larger one:**

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
whoosh = Foley::Swish.new(band: filter(:bandpass, 700.0, 1.4), span: 3200.0, curve: 1.3, length: 0.25)
write("whoosh", whoosh)
write("whoosh-large", whoosh.with(band: filter(:bandpass, 250.0, 1.4), span: 1400.0, length: 0.7))
```
<!-- SPDX-SnippetEnd -->

**A sword drawn, and two that meet.** The blade scrapes, and then rings:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
def tones(pairs) = pairs.map { |ratio, level| Foley::Partial.new(ratio, level) }

scrape = Foley::Scrape.new(band: filter(:bandpass, 1800.0, 3.0), span: 5200.0, every: 64, length: 0.32)
blade = Foley::Metal.new(pitch: 1568.0, partials: tones([[1.0, 1.0], [2.31, 0.4], [3.98, 0.18]]), ring: 0.7, beat: 2.3, spread: 0.6, attack: 0.001, length: 3.5)
write("sword", scrape.over(blade.shaped(0.3).delayed(0.24)))

clash = blade.with(pitch: 523.0, partials: tones([[1.0, 1.0], [1.58, 0.7], [2.41, 0.55], [3.73, 0.35], [5.17, 0.2]]), ring: 0.45)
strike = Foley::Burst.new(filter: filter(:bandpass, 5200.0, 0.9), attack: 0.0004, fall: 0.012, length: 0.06)
write("clash", clash.over(strike))
```
<!-- SPDX-SnippetEnd -->

**Something that rushes toward you.** A cymbal, backward:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
write("rise", Foley::Crash.new(decay: 3.0, attack: 0.003, release: 0.5, length: 1.5).backward)
```
<!-- SPDX-SnippetEnd -->

## Explosions and weather

**An explosion.** A crack, a long low roar, and a thump that you feel:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
crack = Foley::Burst.new(filter: filter(:lowpass, 5000.0), attack: 0.001, fall: 0.05, length: 0.4)
roar = Foley::Burst.new(filter: filter(:lowpass, 350.0), attack: 0.01, fall: 0.6, length: 3.0)
boom = Foley::Thump.new(pitch: 75.0, drop: 0.6, glide: 0.15, fall: 0.35, attack: 0.003, length: 2.0)
write("explosion", crack.over(roar.varied(1).shaped(2.0)).over(boom))
```
<!-- SPDX-SnippetEnd -->

**Wind.** Noise through a filter that wanders:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
Gusts = Data.define(:low, :high) do
  def at(time) = low + ((high - low) * (Math.sin(time * 2.1) + Math.sin(time * 3.7) + 2) / 4)
end

write("wind", Foley::Air.new(length: 6.0).through(filter(:bandpass, Gusts.new(low: 250.0, high: 700.0), 2.0)).shaped(Edges.new(6.0)))
```
<!-- SPDX-SnippetEnd -->

**Rain.** Steady noise without its lows, and drops that fall nearby:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
rain = Foley::Air.new(length: 6.0).through(filter(:highpass, 900.0)).through(filter(:lowpass, 7000.0)).shaped(Edges.new(6.0))
drop = Foley::Tone.new(wave: :sine, from: 700.0, to: 1500.0, length: 0.05, attack: 0.002)

desk = Foley::Desk.new(seconds: 6.0).play(:rain, rain, at: 0.0, gain: 0.12)
(1..40).each do |index|
  chance = TAKE.varied(index).random
  pitch = chance.rand(500.0..1100.0)
  desk = desk.play(:drops, drop.with(from: pitch, to: pitch * 2), at: chance.rand(0.5..5.5), gain: chance.rand(0.02..0.1), pan: chance.rand(-0.8..0.8))
end
File.binwrite("rain.wav", Foley::Wave.new(desk.record(TAKE), rate: TAKE.rate, peak: -12.0).encoded)
```
<!-- SPDX-SnippetEnd -->

**Thunder.** Very low noise that rolls as it fades:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
Roll = Data.define do
  def at(time) = [time / 0.05, 1.0].min * Math.exp(-0.8 * time) * (0.65 + (0.35 * Math.sin(time * 9.0) * Math.sin(time * 4.3)))
end

write("thunder", Foley::Air.new(length: 7.0).through(filter(:lowpass, 140.0)).shaped(Roll.new))
```
<!-- SPDX-SnippetEnd -->

**A fire.** A low rush, and crackles at random:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
rush = Foley::Air.new(length: 5.0).through(filter(:lowpass, 300.0)).shaped(Edges.new(5.0))
crackle = Foley::Burst.new(filter: filter(:highpass, 2500.0), attack: 0.0003, fall: 0.003, length: 0.02)

fire = Foley::Desk.new(seconds: 5.0).play(:rush, rush, at: 0.0, gain: 0.3)
(1..90).each do |index|
  chance = TAKE.varied(index).random
  fire = fire.play(:crackles, crackle, at: chance.rand(0.3..4.7), gain: chance.rand(0.1..0.8), pan: chance.rand(-0.4..0.4), variation: index)
end
File.binwrite("fire.wav", Foley::Wave.new(fire.record(TAKE), rate: TAKE.rate, peak: -6.0).encoded)
```
<!-- SPDX-SnippetEnd -->

## Machines and bodies

**A siren.** An exact note whose pitch swings:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
Swing = Data.define(:middle, :reach, :per_second) do
  def at(time) = middle + (reach * Math.sin(2 * Math::PI * per_second * time))
end

write("siren", Foley::Horn.new(pitch: Swing.new(middle: 800.0, reach: 250.0, per_second: 0.4), harmonics: [0.5, 0.3, 0.2, 0.1], breath: 1.0, attack: 0.1, release: 0.1, length: 5.0, human: 0))
```
<!-- SPDX-SnippetEnd -->

**An engine that speeds up.** The creak again, longer and through a lower filter:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
engine = Foley::Horn.new(pitch: Climb.new(from: 28.0, to: 75.0, seconds: 3.0), harmonics: [0.05] * 40, breath: 1.0, attack: 0.2, release: 0.3, length: 4.0)
write("engine", engine.through(filter(:lowpass, 450.0, 1.5)))
```
<!-- SPDX-SnippetEnd -->

**A heartbeat:**

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
beat = Foley::Thump.new(pitch: 62.0, drop: 0.35, glide: 0.04, fall: 0.05, attack: 0.008, length: 0.3)
pair = beat.over(beat.shaped(0.7).delayed(0.3))
write("heartbeat", pair.over(pair.delayed(1.0)))
```
<!-- SPDX-SnippetEnd -->

## Make a recipe yours

Change one number at a time, and [listen after each](hear-a-sound.md). [What a sound is made of](../explanation/what-a-sound-is-made-of.md) has the reasons behind this table.

| To make it | Change |
| - | - |
| Larger, or farther below you | Lower every pitch, the filters' too, and make it last longer |
| Smaller, or lighter | Raise every pitch, and make it shorter |
| Harder | Shorten the `attack`, and raise the pitch of the noise's filter |
| Softer, or behind a wall | Put it `through` a `:lowpass` filter, at 300 to 1,000 hertz |
| Ring for longer | Lower a `decay`, or raise a `ring` or a `fall`. Raise the `length` too, to about 5 times the `ring` or the `fall`, or the sound ends with a click |
| Rounder, with less noise | Turn the noise down, with `noise` or `shaped` |
| Different each time | [Give each play another `variation`](vary-repeated-sounds.md) |

When one sound isn't enough, add what's missing with `over`, or put what comes next after it with `followed_by`. Two sounds of the same class, such as two [`Burst`](https://foley.setdef.com/docs/latest/Foley/Burst.html)s, have the same noise, so [call `varied(1)`](vary-repeated-sounds.md#vary-the-parts-of-one-sound) on one of them.
