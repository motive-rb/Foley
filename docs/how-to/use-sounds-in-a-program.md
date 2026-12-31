<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to use sounds in a game or an app

Foley takes about as long to make some sounds as they last, so make them before your program needs them. This guide shows you how to build sound files with Rake, how to hand samples straight to an audio library, and how to make a sound that loops.

## Build the files ahead of time

Keep the descriptions in one file, `sounds.rb`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "foley"

module Sounds
  RATE = 44_100

  def self.step
    heel = Foley::Thump.new(pitch: 85.0, drop: 0.4, glide: 0.02, fall: 0.03, attack: 0.002, length: 0.15)
    sole = Foley::Burst.new(filter: Foley::Filter.new(:lowpass, 1200.0, 0.7), attack: 0.002, fall: 0.02, length: 0.12)
    heel.over(sole)
  end

  def self.coin
    low, high = %w[B5 E6].map { Foley.hertz(it) }
    first = Foley::Tone.new(wave: :square, from: low, to: low, length: 0.08, attack: 0.002)
    first.followed_by(first.with(from: high, to: high, length: 0.4))
  end

  # The bytes of a file in one channel.
  def self.file(sound, variation: 0)
    take = Foley::Take.new(rate: RATE, seed: 42).varied(variation)
    Foley::Wave.new([Foley::Clip.record(sound, take)], rate: RATE, peak: -3.0).encoded
  end
end
```
<!-- SPDX-SnippetEnd -->

Then let Rake write each one, and only when `sounds.rb` or your version of Foley has changed. This is the `Rakefile` of a project that has Foley in its `Gemfile`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
# Rakefile
directory "assets"
task :sounds

sources = ["sounds.rb", "Gemfile.lock"]
{ "coin" => [:coin, 0], "step-1" => [:step, 1], "step-2" => [:step, 2], "step-3" => [:step, 3] }.each do |name, (sound, variation)|
  path = "assets/#{name}.wav"
  file path => ["assets", *sources] do
    require_relative "sounds"
    File.binwrite(path, Sounds.file(Sounds.public_send(sound), variation:))
  end
  task sounds: path
end
```
<!-- SPDX-SnippetEnd -->

Run `rake sounds` before you start or package the program.

- **Make a few of whatever repeats.** Write three to five [variations](vary-repeated-sounds.md) of a step or a hit, and have the program choose one at random each time.
- **Write one channel for a sound with a place in the world.** Most game libraries place only such sounds, and play a stereo file as it is.
- **Match the rate of your audio library.** 44,100 and 48,000 are the usual ones. Any other is converted while it plays.

If size matters, convert the files with [FFmpeg](https://ffmpeg.org). A WAVE file of one channel takes 88,200 bytes a second at this rate:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
ffmpeg -i assets/coin.wav assets/coin.ogg
```
<!-- SPDX-SnippetEnd -->

## Hand over samples

If your library takes samples, you don't need a file. A clip's `levels` are Floats, by convention from -1 to 1. Most libraries want 32-bit floats, one frame after another:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
take = Foley::Take.new(rate: 44_100, seed: 42)
clip = Foley::Clip.record(Sounds.coin, take)
mono = clip.levels.pack("e*")

stereo = Foley::Desk.new(seconds: 1.0).play(:coin, Sounds.coin, at: 0.0, pan: -0.5).record(take)
interleaved = stereo.map(&:levels).transpose.flatten.pack("e*")
```
<!-- SPDX-SnippetEnd -->

A library that reads sound files can often read one from memory: give it what `Sounds.file` returns, which is [a whole WAVE file](../reference/wave-files.md). Levels past 1 aren't cut off here, as they are in a file, so check `clip.loudest` first.

## Make a sound that loops

A loop clicks if its end doesn't lead into its start. For steady sounds, such as wind, rain, or a motor, record a little more than you need, and blend the extra into the beginning:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
# The clip, shorter by `seconds`, which blend its end into its start.
def looped(clip, seconds, take)
  blend = take.round(seconds)
  levels = clip.levels[0...-blend]
  clip.levels.last(blend).each_with_index do |level, index|
    angle = Math::PI / 2 * index / blend
    levels[index] = (levels[index] * Math.sin(angle)) + (level * Math.cos(angle))
  end
  Foley::Clip.new(levels)
end

wind = Foley::Air.new(length: 5.0).through(Foley::Filter.new(:bandpass, 450.0, 2.0))
loop = looped(Foley::Clip.record(wind, take), 1.0, take)
File.binwrite("wind.wav", Foley::Wave.new([loop], rate: 44_100, peak: -6.0).encoded)
```
<!-- SPDX-SnippetEnd -->

That gives 4 seconds that can go round for as long as you like. Listeners notice a gust that comes back, so make a loop that has one at least 20 seconds long.

Music needs something else, because its last notes ring on over the start of the next round. Play it twice on one desk, and keep the second time through, which starts with what's left of the first:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
round = 2.0
string = Foley::Twang.new(pitch: 220.0, bright: 0.7, place: 0.2, ring: 0.3, length: 1.5)
twice = Foley::Desk.new(seconds: 2 * round)
[0.0, round].each do |start|
  %w[A3 C4 E4 D4].each_with_index do |note, index|
    twice = twice.play(:tune, string.with(pitch: Foley.hertz(note)), at: start + (index * 0.5), gain: 0.5, variation: index)
  end
end

tune = twice.record(take).map { Foley::Clip.new(it.levels.last(take.round(round))) }
File.binwrite("tune.wav", Foley::Wave.new(tune, rate: 44_100, peak: -1.0).encoded)
```
<!-- SPDX-SnippetEnd -->

Give a note the same `variation` both times, as here, and the join can't be heard.
