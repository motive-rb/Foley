<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# Make a beat

In this tutorial we'll write a Ruby program that makes four and a half seconds of music: a kick drum, a snare, hi-hats, and a bass line, playing in a small room. It ends up about 30 lines long, and every sound in it comes from numbers that you can change.

If you get stuck, ask on [the forum](https://forum.setdef.com/c/motive). You need Ruby 4.0 or later, and headphones if you have them. A laptop's speakers can hardly play notes as low as a kick drum's.

## Install Foley

Install the gem, and make a folder to work in. If anything goes wrong, [the guide to installing Foley](../how-to/install-foley.md) has the usual causes:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
gem install foley
mkdir beat
cd beat
```
<!-- SPDX-SnippetEnd -->

## Make one sound

Make a file called `beat.rb`, with this in it:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "foley"

kick = Foley::Kick.new(pitch: 48.0, sweep: 110.0, snap: 28.0, decay: 9.0, length: 0.5)

take = Foley::Take.new(rate: 48_000, seed: 42)
clip = Foley::Clip.record(kick, take)
puts clip.inspect
File.binwrite("beat.wav", Foley::Wave.new([clip], rate: 48_000, peak: -1.0).encoded)
```
<!-- SPDX-SnippetEnd -->

Run it:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
ruby beat.rb
```
<!-- SPDX-SnippetEnd -->

It prints one line:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
#<data Foley::Clip 24000 samples, lead=nil>
```
<!-- SPDX-SnippetEnd -->

There's a new file in the folder, `beat.wav`. Play it. On macOS, run `afplay beat.wav`. On Linux, run `aplay beat.wav`. On Windows, run `start beat.wav`. You hear one short, low thump: a kick drum.

Let's look at what each line did.

- **`Kick.new` described a drum.** Its pitch falls to 48 hertz, from 110 above that, and it's over in half a second. Nothing had made a sound yet.
- **`Take.new` said how to render.** The rate is how many samples there are in each second. We'll come to the seed.
- **`Clip.record` rendered the drum.** The clip holds 24,000 samples, which is half a second at 48,000 a second.
- **`Wave.new(…).encoded` turned the samples into a file.** With a `peak` of -1.0, the loudest moment is almost as loud as a file can be.

## Change one number

What do you think happens if the pitch falls from much higher up? In `beat.rb`, change `sweep: 110.0` to `sweep: 900.0`. Run the program and play the file again.

The drum has become a zap, like a toy ray gun. The low end is the same, and so is the length. Only the fall is different, because it's all that you changed.

Try another number if you like. With `snap: 8.0`, the pitch takes longer to fall, and with `pitch: 90.0`, the drum is smaller. When you're done, put the numbers back as they were.

## Put the drum on a desk

One drum isn't a beat. To play several sounds together, we put them on a `Desk`, which is Foley's mixing desk. Each sound goes on a strip, which has a name, at a time in seconds. Change `beat.rb` to this:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
# Wrong: the file is silent.
require "foley"

kick = Foley::Kick.new(pitch: 48.0, sweep: 110.0, snap: 28.0, decay: 9.0, length: 0.5)

desk = Foley::Desk.new(seconds: 4.5)
8.times do |beat|
  desk.play(:kick, kick, at: beat * 0.5)
end

take = Foley::Take.new(rate: 48_000, seed: 42)
clips = desk.record(take)
puts "#{desk.plays.size} sounds"
File.binwrite("beat.wav", Foley::Wave.new(clips, rate: 48_000, peak: -1.0).encoded)
```
<!-- SPDX-SnippetEnd -->

Run it, and look at what it prints:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
0 sounds
```
<!-- SPDX-SnippetEnd -->

The file is four and a half seconds of silence. We told the desk to play eight kicks, and it has none.

This surprises almost everyone once. [A desk never changes](../explanation/descriptions-and-takes.md#a-sound-is-a-value). `play` gives you *another* desk, with one more sound on it, and we threw each of those away. So keep it: write `desk =` in front.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
8.times do |beat|
  desk = desk.play(:kick, kick, at: beat * 0.5)
end
```
<!-- SPDX-SnippetEnd -->

Run the program again:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
8 sounds
```
<!-- SPDX-SnippetEnd -->

Now play the file. The kick lands every half a second, eight times. That's 120 beats a minute, the speed of a lot of dance music.

## Add the snare and the hats

Under the line that makes the `kick`, add a snare drum and a hi-hat:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
snare = Foley::Hit.new(noise: 0.8, pitch: 190.0, tone: 0.5, decay: 18.0, length: 0.22)
hat = Foley::Hat.new(decay: 70.0, length: 0.06)
```
<!-- SPDX-SnippetEnd -->

Then change the loop, so that the snare plays on every second beat, and a hat on each beat and halfway to the next:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
8.times do |beat|
  time = beat * 0.5
  desk = desk.play(:kick, kick, at: time)
  desk = desk.play(:snare, snare, at: time) if beat.odd?
  desk = desk.play(:hats, hat, at: time)
  desk = desk.play(:hats, hat, at: time + 0.25)
end
```
<!-- SPDX-SnippetEnd -->

Run it. It prints `28 sounds`, and it's a beat. But the hats are far too loud, and we'll fix that first.

## Balance the strips

Everything on a strip goes through that strip's `gain`, which multiplies it. A gain of 1 leaves a sound as loud as it was. Add these lines after the one that makes the `desk`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
desk = desk.strip(:kick, gain: 0.9)
desk = desk.strip(:snare, gain: 0.4)
desk = desk.strip(:hats, gain: 0.12)
```
<!-- SPDX-SnippetEnd -->

Run it and listen. The kick leads now, and the hats tick along behind it.

Listen to the hats alone for a moment. A real hi-hat never makes the same sound twice, and these do. Each one is the same 2,880 samples, so it's a little like a machine gun.

## Make each hat different

A hat is noise, and which noise it is depends on the seed in our `take`. To give each play other noise, give it another `variation`, which is any whole number. Change the lines in the loop that play the snare and the hats:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
  desk = desk.play(:snare, snare, at: time, variation: beat) if beat.odd?
  desk = desk.play(:hats, hat, at: time, variation: beat * 2)
  desk = desk.play(:hats, hat, at: time + 0.25, variation: (beat * 2) + 1)
```
<!-- SPDX-SnippetEnd -->

Listen again. The change is small, and the hats now sound struck, one by one. Run the program as often as you like: they differ from each other, but the file is the same every time, because the seed and the variations are. [Why that works](../explanation/seeds-and-variations.md) is a story for later.

## Add a bass line

Next, something to hum. Under the line that makes the `hat`, add a bass note:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
bass = Foley::Bass.new(pitch: Foley.hertz("E2"), overtone: Foley::Partial.new(2, 0.35), attack: 0.01, decay: 2.2, release: 0.03, length: 0.45)
```
<!-- SPDX-SnippetEnd -->

`Foley.hertz` turns the name of a note into its frequency. We only need to describe the bass once, because `with` makes a copy of any sound with something changed. After the loop, add another, which plays a different note on each beat:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
%w[E2 E2 G2 E2 A2 A2 G2 D2].each_with_index do |note, index|
  desk = desk.play(:bass, bass.with(pitch: Foley.hertz(note)), at: index * 0.5)
end
```
<!-- SPDX-SnippetEnd -->

And balance it, after the line for the hats:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
desk = desk.strip(:bass, gain: 0.3)
```
<!-- SPDX-SnippetEnd -->

It prints `36 sounds`. Play the file, and there's a tune under the drums.

The bass and the kick both start on the beat, and both are low, so they blur into each other. We can make the bass step aside each time that the kick lands. Change the line that you just added:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
desk = desk.strip(:bass, gain: 0.3, dips: 0.6, under: :kick)
```
<!-- SPDX-SnippetEnd -->

The bass now loses 0.6 of its level at each kick, and comes back in a quarter of a second. Listen for the kick: it's clearer, though it's no louder than before.

## Put it in a room

So far, the drums aren't anywhere. Each one stops dead, as nothing does in a real room. Let's put a room around them. Change the line that makes the `desk` into these two:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
room = Foley::Room.new(feedback: 0.8, damping: 0.45, spread: 23, tail: 0.0, level: 0.2)
desk = Foley::Desk.new(seconds: 4.5, room:)
```
<!-- SPDX-SnippetEnd -->

Run it. The program takes a few seconds now, since Foley works out every echo of every sample. Then listen on headphones: the snare has a space around it, to the left and to the right.

Low sounds get muddy in a room, so let's keep most of the kick and the bass out of it. A strip's `share` is how much of it goes to the room. Change the lines for those two strips:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
desk = desk.strip(:kick, gain: 0.9, share: 0.1)
```
<!-- SPDX-SnippetEnd -->

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
desk = desk.strip(:bass, gain: 0.3, share: 0.1, dips: 0.6, under: :kick)
```
<!-- SPDX-SnippetEnd -->

## The whole program

Here's everything. If yours sounds different, compare the two:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "foley"

kick = Foley::Kick.new(pitch: 48.0, sweep: 110.0, snap: 28.0, decay: 9.0, length: 0.5)
snare = Foley::Hit.new(noise: 0.8, pitch: 190.0, tone: 0.5, decay: 18.0, length: 0.22)
hat = Foley::Hat.new(decay: 70.0, length: 0.06)
bass = Foley::Bass.new(pitch: Foley.hertz("E2"), overtone: Foley::Partial.new(2, 0.35), attack: 0.01, decay: 2.2, release: 0.03, length: 0.45)

room = Foley::Room.new(feedback: 0.8, damping: 0.45, spread: 23, tail: 0.0, level: 0.2)
desk = Foley::Desk.new(seconds: 4.5, room:)
desk = desk.strip(:kick, gain: 0.9, share: 0.1)
desk = desk.strip(:snare, gain: 0.4)
desk = desk.strip(:hats, gain: 0.12)
desk = desk.strip(:bass, gain: 0.3, share: 0.1, dips: 0.6, under: :kick)

8.times do |beat|
  time = beat * 0.5
  desk = desk.play(:kick, kick, at: time)
  desk = desk.play(:snare, snare, at: time, variation: beat) if beat.odd?
  desk = desk.play(:hats, hat, at: time, variation: beat * 2)
  desk = desk.play(:hats, hat, at: time + 0.25, variation: (beat * 2) + 1)
end

%w[E2 E2 G2 E2 A2 A2 G2 D2].each_with_index do |note, index|
  desk = desk.play(:bass, bass.with(pitch: Foley.hertz(note)), at: index * 0.5)
end

take = Foley::Take.new(rate: 48_000, seed: 42)
clips = desk.record(take)
puts "#{desk.plays.size} sounds"
File.binwrite("beat.wav", Foley::Wave.new(clips, rate: 48_000, peak: -1.0).encoded)
```
<!-- SPDX-SnippetEnd -->

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
36 sounds
```
<!-- SPDX-SnippetEnd -->

You've made four instruments out of numbers, played them in time, and mixed them in a room, in stereo. Change a note, a gain, or a drum, and run it again. It's yours.

You should now be comfortable describing a sound, changing one with `with`, and putting sounds on a desk. Next, in [Score a scene](score-a-scene.md), we'll build sounds out of other sounds, and time them to a story.
