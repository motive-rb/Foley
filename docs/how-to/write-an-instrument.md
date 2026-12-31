<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to write an instrument

When none of [Foley's instruments](../reference/instruments.md) is the one that you need, write a class. It goes wherever theirs do. This guide shows you which of three kinds to write, and how.

| Write | When the level at a moment depends on |
| - | - |
| [An instrument](#write-an-instrument) | The time alone, as for tones that fade |
| [An instrument with noise](#add-noise) | The time, and noise, as for a drum or a shaker |
| [A sound with a voice](#remember-what-came-before) | The levels before it, as for a string or a filter |

Before you start, try to get there with the methods that sounds have, such as `over`, `through`, and `shaped`. They cover most of what people want, and they're less to write. The [recipes](make-sound-effects.md) show how far they go.

## Write an instrument

Give a class a `length` in seconds, and a `level` that takes a time and returns a number from -1 to 1. A `Data` class is a good start, since two instruments with the same numbers are then equal, and `with` makes a changed copy:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "foley"

Whistle = Data.define(:pitch, :length) do
  include Foley::Timed

  def level(time)
    tone = Foley::Curve.sine(pitch, time) + (0.2 * Foley::Curve.sine(pitch, time, 2))
    tone * Foley::Curve.rise(time, 0.03) * Foley::Curve.release(time, length, 0.08) * 0.8
  end
end

take = Foley::Take.new(rate: 48_000, seed: 42)
whistle = Whistle.new(pitch: 1200.0, length: 0.6)
clip = Foley::Clip.record(whistle, take)
File.binwrite("whistle.wav", Foley::Wave.new([clip], rate: 48_000, peak: -3.0).encoded)
```
<!-- SPDX-SnippetEnd -->

- **[`Foley::Curve`](https://foley.setdef.com/docs/latest/Foley/Curve.html)** has the shapes that most instruments are made of: `sine`, `rise`, `decay`, `fall`, and `release`. Here, the tone rises over 30 milliseconds and falls silent over its last 80. A sound that starts or stops at once clicks.
- **`include Foley::Timed`** adds the methods of a sound, such as `delayed` and `through`. A desk and a clip can play your class without it.

The class can now do all that Foley's can:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
desk = Foley::Desk.new(seconds: 2.0)
  .play(:whistles, whistle, at: 0.0)
  .play(:whistles, whistle.with(pitch: 1600.0).delayed(0.1), at: 0.6)
```
<!-- SPDX-SnippetEnd -->

For tones that ring and die away, add up [`Foley::Ringer`](https://foley.setdef.com/docs/latest/Foley/Ringer.html)s, one for each tone:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
class Glass < Data.define(:length)
  include Foley::Timed

  TONES = [[880.0, 0.6, 0.8], [2430.0, 0.25, 0.3], [4710.0, 0.1, 0.15]].map do |pitch, loudness, ring|
    Foley::Ringer.new(Foley::Curve::TURN * pitch, loudness, 1.0, ring)
  end

  def level(time) = TONES.sum { it.at(time) }
end
```
<!-- SPDX-SnippetEnd -->

## Add noise

Add a `source`, which returns the kind of noise: [`Foley::WhiteNoise`](https://foley.setdef.com/docs/latest/Foley/WhiteNoise.html), or [`Foley::Hiss`](https://foley.setdef.com/docs/latest/Foley/Hiss.html), which has less of the lows. Foley then calls `level` with the time and the noise there:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
class Shaker < Data.define(:decay, :length)
  include Foley::Noisy

  def level(time, drawn) = drawn * Foley::Curve.rise(time, 0.01) * Foley::Curve.decay(time, decay) * 0.5

  def source = Foley::Hiss
end

shaker = Shaker.new(decay: 40.0, length: 0.15)
```
<!-- SPDX-SnippetEnd -->

> [!WARNING]
> Take your noise from `drawn`, and never from Ruby's `rand`. With `rand`, the sound is another one each time that you render, and neither the seed nor a variation has any effect on it.

The noise [goes by the name of the class](../explanation/seeds-and-variations.md#a-stream-for-each-class). So give each class a name by assigning it to a constant, or all of your unnamed classes get the same noise.

## Remember what came before

Some sounds feed on themselves. In a plucked string, each level is made of two from one swing earlier. For those, write a `voice`, which takes the take and returns a [`Foley::Voice`](https://foley.setdef.com/docs/latest/Foley/Voice.html): how many samples there are, and what gives each one.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
Harp = Data.define(:pitch, :length) do
  include Foley::Sound

  def voice(take)
    noise = Foley::WhiteNoise.new(self, take)
    # Averaging two samples makes each swing half a sample shorter, so start with half a sample more.
    string = Array.new((take.rate.fdiv(pitch) + 0.5).round) { noise.next }
    level = lambda do |_index|
      string << ((string[0] + string[1]) * 0.498)
      string.shift
    end
    Foley::Voice.new(size: take.round(length), level:)
  end
end

harp = Harp.new(pitch: 330.0, length: 1.5)
```
<!-- SPDX-SnippetEnd -->

Foley asks for each index once, in order from 0, so the lambda can remember as much as it likes. Make whatever it remembers inside `voice`, as `string` is here. Kept in the object, it would still be there the second time that the sound plays.

## Check it

- **Its tuning,** if it has a pitch:

  <!--
  SPDX-SnippetBegin
  SPDX-License-Identifier: MIT-0
  SPDX-SnippetCopyrightText: 2026 setdef
  -->
  ```ruby
  note = Foley::Clip.record(harp, take)
  Foley.cents(note, from: 330.0, rate: 48_000, during: 0.3..).round(1) # => -0.5
  ```
  <!-- SPDX-SnippetEnd -->

  That's in cents, of which a semitone has 100. The `during` leaves out the pluck, which is mostly noise.
- **Its loudest level.** Past 1, it's cut off in the file unless something turns it down:

  <!--
  SPDX-SnippetBegin
  SPDX-License-Identifier: MIT-0
  SPDX-SnippetCopyrightText: 2026 setdef
  -->
  ```ruby
  Foley::Clip.record(whistle, take).loudest.round(2) # => 0.85
  ```
  <!-- SPDX-SnippetEnd -->
- **Its speed.** Foley calls `level` 48,000 times for each second of sound, so anything that's the same every time belongs in a constant, as in `Glass`.

Don't use the names `voice` and `source` for anything else in the class. Foley decides how to play an object by whether it has them.
