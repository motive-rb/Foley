<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# Units

Give any number as an Integer or a Float. What measures something reads back as a Float. What counts something, such as a rate, a seed, or `players`, stays an Integer.

## Time

Every time and length is in seconds, but for these, which are in samples: [`Clip#size`](https://foley.setdef.com/docs/latest/Foley/Clip.html#method-i-size), [`Clip#lead`](https://foley.setdef.com/docs/latest/Foley/Clip.html#attribute-i-lead), the `at:` of [`Clip.mix`](https://foley.setdef.com/docs/latest/Foley/Clip.html#method-c-mix), [`Voice`](https://foley.setdef.com/docs/latest/Foley/Voice.html)'s numbers, [`Room#spread`](https://foley.setdef.com/docs/latest/Foley/Room.html#attribute-i-spread), [`Scrape#every`](https://foley.setdef.com/docs/latest/Foley/Scrape.html#attribute-i-every), and what you give a `Delay`, a `Comb`, an `Allpass`, or a `Reverberator`.

A [`Take`](https://foley.setdef.com/docs/latest/Foley/Take.html) converts between the two:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "foley"

take = Foley::Take.new(rate: 48_000, seed: 1)
take.round(0.35)  # => 16800
take.time(16_800) # => 0.35
```
<!-- SPDX-SnippetEnd -->

A sound lasts the nearest whole number of samples to its `length`. A [`Tone`](https://foley.setdef.com/docs/latest/Foley/Tone.html) lasts as many as fit.

## Fading

Three words say how a sound dies away, and two of them are seconds where the third isn't.

| Setting | Counts | Falls to 1/e, about 0.37, in | Larger means |
| - | - | - | - |
| `ring`, `fall` | Seconds | That many seconds | Longer |
| `decay` | How many times a second | 1 / `decay` seconds | Shorter |

So a `decay` of 20 is a `fall` of 0.05. In a [`Bell`](https://foley.setdef.com/docs/latest/Foley/Bell.html), a partial's time is its `ring / (damping + ratio)`.

| After this many times 1/e | The level is | In decibels |
| - | - | - |
| 1 | 0.37 | -8.7 |
| 3 | 0.05 | -26 |
| 5 | 0.007 | -43 |
| 6.9 | 0.001 | -60 |

`attack` and `release` are seconds too, and the whole of the rise or the fall.

## Pitch

A pitch is a frequency in hertz. [`Foley.hertz`](https://foley.setdef.com/docs/latest/Foley.html#method-c-hertz) makes one from a note's name or its MIDI number:

| Note | MIDI | Hertz |
| - | - | - |
| `"A0"`, the lowest of a piano | 21 | 27.5 |
| `"E2"`, the lowest of a guitar | 40 | 82.4 |
| `"C4"`, middle C | 60 | 261.6 |
| `"A4"` | 69 | 440.0 |
| `"C8"`, the highest of a piano | 108 | 4186.0 |

An octave doubles a pitch. A semitone multiplies it by 2 to the power of 1/12, about 1.0595, and has 100 cents. [`Horn#cents`](https://foley.setdef.com/docs/latest/Foley/Horn.html#attribute-i-cents), [`Shake#width`](https://foley.setdef.com/docs/latest/Foley/Shake.html#attribute-i-width), and [`Foley.cents`](https://foley.setdef.com/docs/latest/Foley.html#method-c-cents) count cents.

A [`Partial`](https://foley.setdef.com/docs/latest/Foley/Partial.html)'s ratio and a [`Pad`](https://foley.setdef.com/docs/latest/Foley/Pad.html)'s `detune` multiply a pitch. [`Ringer#turns`](https://foley.setdef.com/docs/latest/Foley/Ringer.html#attribute-i-turns) is a frequency in radians a second, which is the hertz times `Foley::Curve::TURN`.

## Level

A level is a number from -1 to 1, where 1 is full scale, the loudest that a file can hold. What multiplies a level is a factor: `gain`, `share`, `shaped`, `scaled`, and the `level` of a `Room` or a `Partial`. At 1, it leaves a level as it was. The `level` of a [`Resonance`](https://foley.setdef.com/docs/latest/Foley/Resonance.html) is what it adds: at 1, a tone at its pitch is twice as loud.

Two things count decibels: a [`Wave`](https://foley.setdef.com/docs/latest/Foley/Wave.html)'s `peak:` and `loudest:`, and a [`Level`](https://foley.setdef.com/docs/latest/Foley/Level.html). There, 0 is full scale, and everything quieter is below 0.

| Factor | Decibels |
| - | - |
| 2 | +6.0 |
| 1.41 | +3.0 |
| 1 | 0 |
| 0.71 | -3.0 |
| 0.5 | -6.0 |
| 0.25 | -12.0 |
| 0.1 | -20.0 |
| 0.01 | -40.0 |

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
factor = 10**(-6 / 20.0)
factor.round(3) # => 0.501
(20 * Math.log10(0.5)).round(1) # => -6.0
```
<!-- SPDX-SnippetEnd -->

`Level` measures two more:

| Unit | Is | From |
| - | - | - |
| LUFS | [How loud something sounds](../explanation/loudness-and-peaks.md) over time, by ITU-R BS.1770. 1 LUFS is 1 decibel. | [`Level#loudness`](https://foley.setdef.com/docs/latest/Foley/Level.html#method-i-loudness) |
| dBTP | The highest level that a player makes, between the samples too | [`Level#peak`](https://foley.setdef.com/docs/latest/Foley/Level.html#method-i-peak) |

## Place

A `pan` goes from -1, the left, through 0, the middle, to 1, the right.

| `pan` | Left | Right |
| - | - | - |
| -1 | 1.41 | 0 |
| 0 | 1 | 1 |
| 0.5 | 0.54 | 1.31 |
| 1 | 0 | 1.41 |

## Filters

A [`Filter`](https://foley.setdef.com/docs/latest/Foley/Filter.html)'s `pitch` is held between 20 hertz and 100 below half the sample rate. This is how much of a tone comes through at some distances from it, with a `q` of 0.707:

| Tone | `:lowpass` | `:highpass` | `:bandpass` |
| - | - | - | - |
| Two octaves below | 0 | -24 | -9 |
| One octave below | 0 | -12 | -3 |
| At the filter's `pitch` | -3 | -3 | 0 |
| One octave above | -12 | 0 | -3 |
| Two octaves above | -25 | 0 | -9 |

The numbers are decibels, for a `pitch` of 1,000 at 48,000 samples a second. A `q` above 0.707 raises a `:lowpass` or a `:highpass` around its `pitch`: 2 by 6 decibels, and 10 by 20. For a `:bandpass`, a higher `q` lets through less on either side.
