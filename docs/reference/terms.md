<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# Terms

Foley uses everyday words where it can. This page has what each one means, and what other audio programs and books call it.

## Foley's words

| In Foley | Is | Elsewhere |
| - | - | - |
| [`Air`](https://foley.setdef.com/docs/latest/Foley/Air.html) | Steady white noise | White noise |
| [`Clip`](https://foley.setdef.com/docs/latest/Foley/Clip.html) | Samples that have been rendered or recorded | Audio buffer, region |
| `decay` | How fast a sound dies away. Larger is faster. | Decay rate |
| [`Desk`](https://foley.setdef.com/docs/latest/Foley/Desk.html) | A mix: which sounds play, and when | Mixer, session, project |
| `dips`, `under`, `recovery` | One strip that [makes way](../how-to/make-way-for-a-sound.md) each time that another plays | Ducking, sidechain compression, release |
| `fall`, `ring` | The seconds that a sound takes to fall to 1/e | Decay time, time constant |
| [`Follower`](https://foley.setdef.com/docs/latest/Foley/Follower.html) | A setting that goes with how loud a clip is | Envelope follower |
| `gain` | What a sound is multiplied by | Volume, fader |
| [`Hiss`](https://foley.setdef.com/docs/latest/Foley/Hiss.html) | White noise with less of its lows | High-passed noise |
| `human` | How far a player strays from exact | Humanize |
| Instrument | A description of one sound, such as a `Kick`, or of a class that you write | Synth, voice, patch |
| `landing` | [The moment of a sound that comes at its cue](../explanation/time-and-cues.md#landing) | Sync point, hit point |
| [`Level`](https://foley.setdef.com/docs/latest/Foley/Level.html) | A measurement of loudness and peaks | Loudness meter |
| [`Master`](https://foley.setdef.com/docs/latest/Foley/Master.html) | A fade in, a fade out, and a soft clip | Mastering chain |
| `peak` | The highest level that a player makes, between the samples too | True peak, inter-sample peak |
| [`Play`](https://foley.setdef.com/docs/latest/Foley/Play.html) | One sound on a desk, with its time, gain, and pan | Event, clip on a timeline |
| `players` | How many people hold a note | Unison voices |
| [`Room`](https://foley.setdef.com/docs/latest/Foley/Room.html) | Echoes around a mix | Reverb |
| `rough` | How much a voice growls | Growl, vocal fry |
| [`Shake`](https://foley.setdef.com/docs/latest/Foley/Shake.html) | How a held note wavers in pitch | Vibrato |
| `share` | How much of a strip goes to the room | Reverb send, wet level |
| [`Strip`](https://foley.setdef.com/docs/latest/Foley/Strip.html) | What the sounds of one part go through together | Channel strip, track, bus |
| `sweep`, `drop` | How far a pitch falls as a sound starts | Pitch envelope |
| [`Take`](https://foley.setdef.com/docs/latest/Foley/Take.html) | One rendering: a sample rate and a seed | Render settings |
| `variation` | [Which of a sound's many performances to play](../explanation/seeds-and-variations.md#variations) | Round robin |
| [`Voice`](https://foley.setdef.com/docs/latest/Foley/Voice.html) | A sound while it's being rendered | |

## Words from audio

| Term | Is |
| - | - |
| Attack | The start of a sound, while it rises |
| Cent | A hundredth of a semitone |
| Decibel | A way to count levels by ratio: 6 more is twice the level |
| Envelope | How a sound's level changes from its start to its end |
| Filter | What lets some pitches through and holds others back. A lowpass lets the low ones through. |
| Full scale | The highest level that a file can hold, which is 1 in Foley |
| Harmonic | A tone at a whole multiple of a sound's pitch |
| Hertz | How many times something repeats in a second |
| LUFS | A unit of [loudness](../explanation/loudness-and-peaks.md#loudness), by the standard ITU-R BS.1770 |
| Overtone, partial | Any tone in a sound. A partial can be at a ratio that isn't whole. |
| Pan | Where a sound is between left and right |
| Release | The end of a held sound, while it falls silent |
| Sample | One of the thousands of numbers a second that make up digital sound. In Foley, never a recording of an instrument. |
| Sample rate | How many samples there are in a second |
| Semitone | The step from one piano key to the next |
| Timbre | What makes two sounds of the same pitch and loudness different |

## What Foley doesn't have

Compressors that work by a threshold, equalizers with several bands, delays with a tempo, MIDI files, soundfonts, plugins such as VST, real-time playback, and speech. Some are short to [write as an effect](../how-to/write-an-effect.md).
