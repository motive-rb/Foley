<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to reach a loudness

Services and broadcasters ask for sound at a certain loudness, so that nobody has to reach for the volume between one thing and the next. This guide shows you how to measure a mix, and bring it to the number that you were given.

## Find the target

A target has two numbers: [a loudness in LUFS, and a ceiling for the peaks in dBTP](../explanation/loudness-and-peaks.md). Use those of whoever plays your file. These are three that publish theirs:

| For | Loudness | Peak |
| - | - | - |
| [Music on Spotify](https://support.spotify.com/us/artists/article/loudness-normalization/) | -14 LUFS | -1 dBTP |
| [Apple Podcasts](https://podcasters.apple.com/support/893-audio-requirements) | -16 LUFS | -1 dBTP |
| [European broadcasters, by EBU R 128](https://tech.ebu.ch/docs/r/r128.pdf) | -23 LUFS | -1 dBTP |

If nobody has given you a number, as for a game or your own website, skip to [the simple way](#if-you-only-need-it-loud-enough).

## Measure the mix

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "foley"

kick = Foley::Kick.new(pitch: 48.0, sweep: 110.0, snap: 28.0, decay: 9.0, length: 0.5)
string = Foley::Twang.new(pitch: 220.0, bright: 0.8, place: 0.2, ring: 0.6, length: 1.0)
desk = Foley::Desk.new(seconds: 4.0).strip(:kick, gain: 0.5).strip(:tune, gain: 0.5)
8.times do |beat|
  desk = desk.play(:kick, kick, at: beat * 0.5)
  desk = desk.play(:tune, string.with(pitch: Foley.hertz(%w[A3 C4 E4 D4][beat % 4])), at: beat * 0.5, variation: beat)
end

take = Foley::Take.new(rate: 48_000, seed: 42)
clips = desk.record(take)
level = Foley::Level.of(clips, rate: 48_000)
puts "#{level.loudness.round(1)} LUFS, #{level.peak.round(1)} dBTP"
```
<!-- SPDX-SnippetEnd -->

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
-17.0 LUFS, -3.3 dBTP
```
<!-- SPDX-SnippetEnd -->

## Bring it there

`reaching` returns the clips at the loudness that you ask for, with nothing above the peak:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
finished = level.reaching(-14.0, peak: -1.0)
File.binwrite("mix.wav", Foley::Wave.new(finished, rate: 48_000).encoded)

reached = Foley::Level.of(finished, rate: 48_000)
puts "#{reached.loudness.round(1)} LUFS, #{reached.peak.round(1)} dBTP"
```
<!-- SPDX-SnippetEnd -->

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
-14.0 LUFS, -1.0 dBTP
```
<!-- SPDX-SnippetEnd -->

> [!IMPORTANT]
> Write the result without a `peak:` or a `loudest:`. Either one turns the whole file up or down again, and it's no longer at your target.

To get louder without passing the peak, Foley turns the mix down for a moment around each high peak. The louder your target, the more often that happens, and the flatter the mix sounds.

## If it raises an error

`ArgumentError: can't bring the clips to … LUFS` means that the peaks leave too little room. The message ends with the nearest loudness that the clips can get to. You have two choices:

- **Ask for less.** Start a tenth or two below the number in the message.
- **Tame the peaks yourself.** Find the strip that has them, by measuring each with `desk.only`, and turn it down, or make its attack softer.

`silence can't be brought to a loudness` means that nothing in the clips is louder than -70 LUFS. Look for the cause under [silence](fix-what-you-hear.md#silence).

## If quiet scenes come up too much

In a scene that's mostly quiet, with a few loud moments, `reaching` [raises the quiet by more than you'd expect](../explanation/loudness-and-peaks.md#turning-up-and-pressing-down). In a hush with three knocks on a door, brought from -21 to -14 LUFS, the hush came up by 8 decibels while the knocks were held down.

To keep the distance between quiet and loud, turn the whole mix up by one amount, and take whatever loudness that gives.

## If you only need it loud enough

Give [`Wave`](https://foley.setdef.com/docs/latest/Foley/Wave.html) a `peak`. It turns the whole mix up or down by one factor, so that its highest moment is there:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
File.binwrite("mix.wav", Foley::Wave.new(clips, rate: 48_000, peak: -1.0).encoded)
```
<!-- SPDX-SnippetEnd -->

Do this for sound effects, for a scene, and for anything that you'll mix again later.
