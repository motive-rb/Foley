<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to write an effect

An effect changes a sound after it's made. Foley comes with filters and a room. This guide shows you how to add others: one that treats each level alone, one that remembers, one that makes a sound longer, and a filter of another shape.

## Change each level

An effect is anything with a `call` that takes a level and the index of its sample, and returns another level. A lambda will do. This one makes a recording sound like an old game, by leaving only 16 steps between silence and full scale:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "foley"

take = Foley::Take.new(rate: 48_000, seed: 42)
kick = Foley::Kick.new(pitch: 48.0, sweep: 110.0, snap: 28.0, decay: 9.0, length: 0.5)
clip = Foley::Clip.record(kick, take)

crush = ->(level, _index) { (level * 16).round / 16.0 }
crushed = clip.map(crush)
```
<!-- SPDX-SnippetEnd -->

And this one bends loud levels instead of cutting them off, as an overdriven amplifier does:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
overdrive = ->(level, _index) { Math.tanh(level * 4) }
driven = clip.map(overdrive)
```
<!-- SPDX-SnippetEnd -->

## Remember earlier levels

Many effects need what came before. Write a class, and keep it there. This one smooths a sound, by moving only a share of the way from the last level to each new one:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
class Smooth
  def initialize(share)
    @share = share
    @last = 0.0
  end

  def call(level, _index) = @last += (level - @last) * @share
end

smoothed = clip.map(Smooth.new(0.1))
```
<!-- SPDX-SnippetEnd -->

> [!WARNING]
> Make a new one for each clip. An effect that remembers would otherwise start the second clip with the end of the first, and in stereo the right would start with the end of the left.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
stereo = Foley::Desk.new(seconds: 0.5).play(:kick, kick, at: 0.0).record(take)

# Wrong: the right side starts with what the left side ended with.
one = Smooth.new(0.1)
stereo.map { it.map(one) }

stereo.map { it.map(Smooth.new(0.1)) }
```
<!-- SPDX-SnippetEnd -->

## Make a sound longer

`map` gives back as many levels as it gets. An echo goes on after the sound has ended, so it needs a voice of its own length. Make it a sound that has another one inside:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
Echo = Data.define(:sound, :seconds, :repeat, :tail) do
  include Foley::Sound

  def voice(take)
    dry = Foley::Sound.of(sound).voice(take)
    delay = Foley::Delay.new(take.round(seconds))
    level = lambda do |index|
      heard = dry.at(index) + (delay.read * repeat)
      delay.write(heard)
      heard
    end
    Foley::Voice.new(size: dry.size + take.round(tail), level:, lead: dry.lead)
  end
end

knocks = Echo.new(sound: kick, seconds: 0.2, repeat: 0.5, tail: 1.5)
desk = Foley::Desk.new(seconds: 3.0).play(:kick, knocks, at: 0.5)
```
<!-- SPDX-SnippetEnd -->

- **[`Foley::Delay`](https://foley.setdef.com/docs/latest/Foley/Delay.html)** remembers as many samples as you say. For each sample, read it, and then write to it.
- **`voice.at(index)`** is 0.0 once the sound is over, so the echo can go on asking.
- **`lead`** passes on [which moment lands](land-on-a-cue.md), in case the sound inside has one.
- **`repeat`** is how much of each echo comes back. At 1 or more, it never dies away.

Now it's [a description](../explanation/descriptions-and-takes.md) too. You can play it, filter it, or put another `Echo` around it.

## Use a filter of another shape

[`Filter`](https://foley.setdef.com/docs/latest/Foley/Filter.html) has a lowpass, a highpass, and a bandpass. For others, such as a notch or a shelf, look up the filter's gains, and give them to a running filter. The [Audio EQ Cookbook](https://www.w3.org/TR/audio-eq-cookbook/) has the formulas.

This notch takes out one pitch, such as the hum of a power line in a recording:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
def notch(pitch, q, rate)
  angle = 2 * Math::PI * pitch / rate
  alpha = Math.sin(angle) / (2 * q)
  scale = 1 + alpha
  middle = -2 * Math.cos(angle) / scale
  Foley::Gains.new([1 / scale, middle, 1 / scale], [middle, (1 - alpha) / scale])
end

shape = Foley::Filter.new(:bandpass, 60.0, 5.0)
clip.map(Foley::Biquad.new(shape, take.rate, notch(60.0, 5.0, take.rate)))
```
<!-- SPDX-SnippetEnd -->

The cookbook gives six numbers. Divide the others by `a0`, and pass `b0`, `b1`, and `b2`, and then `a1` and `a2`. The `Filter` is only there for `retune`, which this one doesn't use.

## Put an effect on part of a mix

A strip has a filter, and can't take an effect of yours. So record the strip apart, change its clips, and mix them again:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
mix = Foley::Desk.new(seconds: 1.0)
  .play(:kick, kick, at: 0.0)
  .play(:hats, Foley::Hat.new(decay: 70.0, length: 0.06), at: 0.5, gain: 0.2)

drums = mix.only(:kick).record(take).map { it.map(overdrive) }
rest = mix.only(:hats).record(take)
whole = drums.zip(rest).map { |sides| Foley::Clip.mix(sides, take) }
```
<!-- SPDX-SnippetEnd -->

For an effect on the whole mix, map the clips that `record` returns.
