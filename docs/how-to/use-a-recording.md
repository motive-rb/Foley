<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to use a recording

Foley doesn't read sound files, but it can mix any samples that you give it. This guide shows you how to read a WAVE file with [the WaveFile gem](https://wavefilegem.com), and to use the recording like any other sound.

Before you publish a recording that somebody else made, check that its license lets you.

## Read the file

Install the gem with `gem install wavefile`. Then read the file as numbers from -1 to 1, in one channel, and make a [`Clip`](https://foley.setdef.com/docs/latest/Foley/Clip.html) of them:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "foley"
require "wavefile"

# The samples of a file, and how many there are in a second.
def read(path, channels)
  reader = WaveFile::Reader.new(path)
  rate = reader.native_format.sample_rate
  samples = reader.read(reader.total_sample_frames).convert(WaveFile::Format.new(channels, :float, rate)).samples
  [samples, rate]
ensure
  reader&.close
end

samples, rate = read("door.wav", :mono)
door = Foley::Clip.new(samples)
```
<!-- SPDX-SnippetEnd -->

## Match the rate

A clip doesn't know its sample rate. Render at the rate of the recording, or it plays too fast or too slow:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
take = Foley::Take.new(rate:, seed: 42)
```
<!-- SPDX-SnippetEnd -->

If your mix has another rate, or you have recordings with several, convert the files first. Foley doesn't do that, and [FFmpeg](https://ffmpeg.org) does:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
ffmpeg -i door.wav -ar 48000 door-48k.wav
```
<!-- SPDX-SnippetEnd -->

## Cut it and place it

To use a part of a recording, take those samples. Fade the end, so that the cut doesn't click:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
def cut(clip, from, to, take) = Foley::Clip.new(clip.levels[take.round(from)...take.round(to)]).faded(0.01, take)

slam = cut(door, 0.5, 1.2, take)
```
<!-- SPDX-SnippetEnd -->

A clip has the methods of every other sound, so you can filter it, turn it around, or lay something over it. If what matters isn't its start, [say what does with `landing`](land-on-a-cue.md#say-which-moment-lands):

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
low = Foley::Thump.new(pitch: 60.0, drop: 0.4, glide: 0.05, fall: 0.1, attack: 0.002, length: 0.5)
heavy = slam.through(Foley::Filter.new(:lowpass, 3000.0, 0.7)).landing(0.05).over(low)

desk = Foley::Desk.new(seconds: 3.0).play(:door, heavy, at: 1.0, gain: 0.5)
```
<!-- SPDX-SnippetEnd -->

## Keep a recording in stereo

A `Clip` has one channel. Read a stereo file as two clips, and play one all the way to each side. A sound panned to one side is [3 decibels louder there](../reference/units.md#place), so turn both down by as much:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
pairs, = read("street.wav", :stereo)
left, right = pairs.transpose.map { Foley::Clip.new(it) }

desk = desk
  .play(:street, left, at: 0.0, pan: -1.0, gain: Math.sqrt(0.5))
  .play(:street, right, at: 0.0, pan: 1.0, gain: Math.sqrt(0.5))
```
<!-- SPDX-SnippetEnd -->
