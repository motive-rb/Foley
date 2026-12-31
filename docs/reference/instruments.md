<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# Instruments

Every class in these tables is in the module `Foley`. Each makes a sound of one channel, with a `length` in seconds, and has the methods of [`Sound`](https://foley.setdef.com/docs/latest/Foley/Sound.html).

- **Varies** says whether another `variation` or `seed` gives a different sound. An exact instrument is always the same.
- **Loudest** is about how far from 0 its levels can get with a play's `gain` at 1. Foley cuts off what's past 1 when it writes a file.

## Drums and hits

| Class | Sounds like | You set | Varies | Loudest |
| - | - | - | - | - |
| [`Kick`](https://foley.setdef.com/docs/latest/Foley/Kick.html) | A kick drum: a sine whose pitch falls | `pitch`, `sweep`, `snap`, `decay` | No | 1 |
| [`Hit`](https://foley.setdef.com/docs/latest/Foley/Hit.html) | A snare drum, or a key's click: noise and a sine | `noise`, `pitch`, `tone`, `decay` | Yes | `noise` + `tone` |
| [`Hat`](https://foley.setdef.com/docs/latest/Foley/Hat.html) | A closed hi-hat: hiss that dies away | `decay` | Yes | 2 |
| [`Crash`](https://foley.setdef.com/docs/latest/Foley/Crash.html) | A crash cymbal: hiss that rises and dies away | `decay`, `attack`, `release` | Yes | 2 |
| [`Thump`](https://foley.setdef.com/docs/latest/Foley/Thump.html) | Something heavy set down: a sine whose pitch falls | `pitch`, `drop`, `glide`, `fall`, `attack` | No | 1 |

A `Kick` and a `Thump` are alike. A `Kick` starts at its loudest, and its pitch falls by a number of hertz. A `Thump` has an `attack`, and its pitch falls by a share.

## Notes that ring and die away

| Class | Sounds like | You set | Varies | Loudest |
| - | - | - | - | - |
| [`Twang`](https://foley.setdef.com/docs/latest/Foley/Twang.html) | A plucked string, by itself or on a body | `pitch`, `bright`, `place`, `ring`, `body` | Yes | 1.1, or more with a `body` |
| [`Pluck`](https://foley.setdef.com/docs/latest/Foley/Pluck.html) | A softer pluck: two tones that fade together | `pitch`, `overtone`, `decay`, `attack` | No | 1 + the overtone's level |
| [`Bass`](https://foley.setdef.com/docs/latest/Foley/Bass.html) | A bass note: two tones that fade together | `pitch`, `overtone`, `attack`, `decay`, `release` | No | 1 + the overtone's level |
| [`Bell`](https://foley.setdef.com/docs/latest/Foley/Bell.html) | A bell or a chime, whose high tones die first | `pitch`, `partials`, `ring`, `damping`, `attack` | No | The partials' levels added up |
| [`Metal`](https://foley.setdef.com/docs/latest/Foley/Metal.html) | Struck metal that shimmers, such as a sword | `pitch`, `partials`, `ring`, `beat`, `spread`, `attack` | No | The partials' levels added up |

## Notes that last

| Class | Sounds like | You set | Varies | Loudest |
| - | - | - | - | - |
| [`Horn`](https://foley.setdef.com/docs/latest/Foley/Horn.html) | Somebody holding a note: a horn, a reed, a bowed string, an organ | `pitch`, `harmonics`, `breath`, `attack`, `release`, `players`, `cents`, `human`, `shake` | Unless `human` is 0 and `players` is 1 | The harmonics added up, and a little more when it's `human` |
| [`Mouth`](https://foley.setdef.com/docs/latest/Foley/Mouth.html) | A voice on a vowel, or a growl | `pitch`, `vowel`, `size`, `rough`, `attack`, `release`, `human`, `shake` | Unless `human` is 0 | 1, and a little more when it's `human` |
| [`Pad`](https://foley.setdef.com/docs/latest/Foley/Pad.html) | A soft chord | `pitches`, `detune`, `chorus`, `attack`, `release` | No | (1 + `chorus`) for each pitch |
| [`Tone`](https://foley.setdef.com/docs/latest/Foley/Tone.html) | A beep, by its wave: `:sine`, `:triangle`, `:square`, or `:noise` | `wave`, `from`, `to`, `attack` | Only `:noise` | 1, and 0.6 for `:square` |

## Noise that moves

| Class | Sounds like | You set | Varies | Loudest |
| - | - | - | - | - |
| [`Air`](https://foley.setdef.com/docs/latest/Foley/Air.html) | Steady hiss, to make wind and rain of | Only its `length` | Yes | 1 |
| [`Burst`](https://foley.setdef.com/docs/latest/Foley/Burst.html) | Paper on paper, a tap, a crack: a moment of noise | `filter`, `attack`, `fall` | Yes | Depends on the filter |
| [`Puff`](https://foley.setdef.com/docs/latest/Foley/Puff.html) | A `Burst` with other noise, so that the two can play at once | As for `Burst` | Yes | Depends on the filter |
| [`Swish`](https://foley.setdef.com/docs/latest/Foley/Swish.html) | Something thrown past you | `band`, `span`, `curve` | Yes | Depends on the filter |
| [`Scrape`](https://foley.setdef.com/docs/latest/Foley/Scrape.html) | A blade drawn | `band`, `span`, `every` | Yes | Depends on the filter |
| [`Slide`](https://foley.setdef.com/docs/latest/Foley/Slide.html) | Cards or paper on cloth | `band`, `sheen`, `grain`, `shimmer`, `roughness` | Yes | Depends on the filters |

## Parts of an instrument

| Class | Is | Goes in |
| - | - | - |
| [`Partial`](https://foley.setdef.com/docs/latest/Foley/Partial.html) | One tone, as a ratio to the pitch and a level | A `Bell`, `Metal`, `Bass`, or `Pluck` |
| [`Resonance`](https://foley.setdef.com/docs/latest/Foley/Resonance.html) | A pitch at which a body rings | The `body` of a `Twang` |
| [`Shake`](https://foley.setdef.com/docs/latest/Foley/Shake.html) | Vibrato | A `Horn` or a `Mouth` |
| [`Filter`](https://foley.setdef.com/docs/latest/Foley/Filter.html) | What lets through some pitches and not others | A `Burst`, `Puff`, `Swish`, `Scrape`, or `Slide` |

## Instruments by the names you know

Foley doesn't have presets. For sound effects by name, there are [recipes](../how-to/make-sound-effects.md). This is the nearest class for each name that people look for, and what to give it.

| Looking for | Start from |
| - | - |
| Acoustic guitar | `Twang` with a `body` of a few `Resonance`s, near 100 and 200 hertz |
| Alarm, siren | `Horn` with a `human` of 0 and a `pitch` that moves |
| Bass guitar | `Bass`, or a `Twang` with a low `pitch` |
| Cello, viola, violin | `Horn` with many `harmonics`, an `attack` of 0.1 or more, and a `shake` |
| Choir | [Several `Mouth`s](../how-to/make-a-voice.md#make-a-choir), each with another variation |
| Clarinet | `Horn` whose odd harmonics are strong and even ones weak |
| Electric organ | `Horn` with a `human` of 0 |
| Flute | `Horn` with two or three `harmonics` |
| Glockenspiel, music box | `Bell` with a high `pitch` |
| Harp | `Twang` with a `place` near 0.5 |
| Marimba | One `Bell` for each tone, laid over each other |
| Piano | Foley doesn't have one. A `Twang` or a `Bell` is the nearest. |
| Sawtooth | `Horn` with a `human` of 0 and `harmonics` of `(1..40).map { 1.0 / it }` |
| Snare drum | `Hit` |
| Square wave | `Tone`, or a `Horn` with `(1..40).map { it.odd? ? 1.0 / it : 0.0 }` |
| Tambourine, shaker | [An instrument that you write](../how-to/write-an-instrument.md#add-noise), with [`Hiss`](https://foley.setdef.com/docs/latest/Foley/Hiss.html) |
| Tom | `Kick` with a higher `pitch` |
| Trombone, trumpet, tuba | `Horn` with a `breath` of 0.7 or more |
| White noise | `Air` |
| Words, speech | Foley can't make them |

A real instrument that you've recorded, or a sound from a library, can be [mixed in as a `Clip`](../how-to/use-a-recording.md).
