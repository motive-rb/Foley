<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to hear a sound while you work on it

Foley writes files, and [doesn't play them](../explanation/descriptions-and-takes.md#why-foley-doesnt-play-aloud). This guide shows you how to get from a change to your ears with one command.

## Play a file

| System | Command |
| - | - |
| macOS | `afplay beat.wav` |
| Linux | `aplay beat.wav`, from the package `alsa-utils` |
| Windows | `start beat.wav`, which opens your media player |

So this renders and plays, on macOS:

```sh
ruby --yjit beat.rb && afplay beat.wav
```

Most editors can run a command each time that you save. Give yours this one. If the wait gets long, see [how to render faster](render-faster.md).

## Play from irb

To try out numbers, make a method that plays any sound or desk. Save this as `hear.rb`:

```ruby
require "foley"

RubyVM::YJIT.enable if defined?(RubyVM::YJIT.enable) # Halves the wait.

PLAYER = case RUBY_PLATFORM
         when /darwin/ then ["afplay", "hear.wav"]
         when /mingw|mswin/ then ["powershell", "-c", "(New-Object Media.SoundPlayer 'hear.wav').PlaySync()"]
         else ["aplay", "-q", "hear.wav"]
         end

# Renders `sound`, or a whole desk, and plays it.
def hear(sound, seed: 42)
  take = Foley::Take.new(rate: 48_000, seed:)
  clips = sound.is_a?(Foley::Desk) ? sound.record(take) : [Foley::Clip.record(sound, take)]
  File.binwrite("hear.wav", Foley::Wave.new(clips, rate: 48_000, peak: -3.0).encoded)
  system(*PLAYER)
end
```

Start `irb -r ./hear.rb`, and change one thing at a time:

```ruby
# In irb
kick = Foley::Kick.new(pitch: 48.0, sweep: 110.0, snap: 28.0, decay: 9.0, length: 0.35)
hear kick
hear kick.with(decay: 5.0)
hear kick.with(decay: 5.0, sweep: 200.0)
```

The `peak` plays everything at the same height, which is good for comparing how two sounds are made. To compare how loud they are, take it out, and turn your volume down first.

## Hear a part of a mix

`only` picks strips, and `with(seconds:)` cuts the end off:

```ruby
# In irb
hear desk.only(:drums, :bass)
hear desk.with(seconds: 4.0)
```

To hear a stretch from the middle, render up to its end, and keep the last part:

```ruby
# The clips of `desk` from `from` seconds to `to`.
def stretch(desk, from, to, take)
  desk.with(seconds: to).record(take).map { Foley::Clip.new(it.levels.drop(take.round(from))) }
end
```

## Look at a sound

A picture shows what's hard to hear, such as a click or a low rumble. [Audacity](https://www.audacityteam.org) opens the files, and shows a sound's shape and its spectrogram.
