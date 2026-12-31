<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to land a sound on a cue

This guide shows you how to make a sound come at the same moment as something that people see: a door that hits its frame, scissors that close, a ball that bounces.

## Work out the time of the cue

[`Desk#play`](https://foley.setdef.com/docs/latest/Foley/Desk.html#method-i-play) takes a time in seconds from the start of the mix. If your cue is a frame of a video, divide by the frame rate. In an editor that counts frames from 0, frame 84 of a video with 24 frames a second starts at 3.5 seconds:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "foley"

FRAMES_PER_SECOND = 24.0
def frame(number) = number / FRAMES_PER_SECOND

frame(84) # => 3.5
```
<!-- SPDX-SnippetEnd -->

For NTSC video, the rate that an editor shows as 29.97 is `30_000 / 1001.0`.

## Play a sound that starts with its moment

Most hits do. A knock, a click, or a drum is at its loudest within a few milliseconds, so play it at the time of the cue:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
thud = Foley::Thump.new(pitch: 90.0, drop: 0.4, glide: 0.05, fall: 0.12, attack: 0.002, length: 0.6)
desk = Foley::Desk.new(seconds: 6.0).play(:effects, thud, at: frame(84))
```
<!-- SPDX-SnippetEnd -->

## Say which moment lands

Other sounds lead up to their moment. A blade scrapes before it stops. A whoosh is loudest in its middle. Say how many seconds into the sound the moment is, with `landing`, and go on giving the time of the cue as `at`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
whoosh = Foley::Swish.new(band: Foley::Filter.new(:bandpass, 700.0, 1.4), span: 3200.0, curve: 1.3, length: 0.4)
desk = desk.play(:effects, whoosh.landing(whoosh.length / 2), at: frame(48))
```
<!-- SPDX-SnippetEnd -->

Foley starts the sound early enough for that moment to come at the cue. Any [setting that moves](../reference/settings-that-move.md) still goes by the time since the sound started, and not since the cue.

For a sound made of two, the moment is often where the second one starts:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
scrape = Foley::Scrape.new(band: Foley::Filter.new(:bandpass, 1800.0, 3.0), span: 5200.0, every: 64, length: 0.25)
click = Foley::Hit.new(noise: 0.6, pitch: 3200.0, tone: 1.0, decay: 260.0, length: 0.025)
snip = scrape.followed_by(click).landing(scrape.length)
desk = desk.play(:effects, snip, at: frame(110))
```
<!-- SPDX-SnippetEnd -->

Take the `length` from the instrument, as here. What `through`, `over`, `followed_by`, and the other methods return doesn't have a `length`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
# Wrong: raises NoMethodError, because the filtered scrape has no length.
soft = scrape.through(Foley::Filter.new(:lowpass, 3000.0, 0.7))
soft.followed_by(click).landing(soft.length)
```
<!-- SPDX-SnippetEnd -->

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
soft = scrape.through(Foley::Filter.new(:lowpass, 3000.0, 0.7))
soft.followed_by(click).landing(scrape.length)
```
<!-- SPDX-SnippetEnd -->

## Build on a sound that lands

A sound keeps its moment, whatever you make of it. Filter the snip, lay something over it, or record it to a clip, and it still lands where the blades meet:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
desk = desk.play(:effects, snip.over(thud), at: frame(120))
```
<!-- SPDX-SnippetEnd -->

Two sounds in a layer land together, when at least one of them has a moment. Here the thud waits for the blades. To choose another moment, call `landing` on the whole.

## Check the result

Put the sound on a desk alone, and find its loudest sample:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
take = Foley::Take.new(rate: 48_000, seed: 42)
alone = Foley::Desk.new(seconds: 6.0).play(:effects, snip.over(thud), at: frame(120))
levels = alone.record(take).first.levels
loudest = levels.each_index.max_by { levels[it].abs }
take.time(loudest).round(2) # => 5.0
```
<!-- SPDX-SnippetEnd -->

If it's late on screen all the same, look for a delay outside Foley. Wireless headphones add one of 0.1 to 0.3 seconds.

A cue that's very near the start of the mix can lose what leads up to it: [whatever comes before 0 is cut off](../explanation/time-and-cues.md#the-edges-of-a-mix), and the rest lands on time.
