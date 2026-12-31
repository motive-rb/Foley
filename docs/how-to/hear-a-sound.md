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

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
ruby --yjit beat.rb && afplay beat.wav
```
<!-- SPDX-SnippetEnd -->

Most editors can run a command each time that you save. Give yours this one. If the wait gets long, see [how to render faster](render-faster.md).

## Play from irb

To try out numbers, make a method that plays any sound or desk. Save this as `hear.rb`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "foley"

RubyVM::YJIT.enable if defined?(RubyVM::YJIT.enable) # Halves the wait.

PLAYER = case RUBY_PLATFORM
         when /darwin/ then ["afplay", "hear.wav"]
         when /mingw|mswin/ then ["powershell", "-c", "(New-Object Media.SoundPlayer 'hear.wav').PlaySync()"]
         else ["aplay", "-q", "hear.wav"]
         end

TAKE = Foley::Take.new(rate: 48_000, seed: 42)

# Plays a sound, a whole desk, or clips that you've recorded.
def hear(what)
  clips = case what
          when Foley::Desk then what.record(TAKE)
          when Array then what
          else [Foley::Clip.record(what, TAKE)]
          end
  File.binwrite("hear.wav", Foley::Wave.new(clips, rate: 48_000, peak: -3.0).encoded)
  system(*PLAYER)
end
```
<!-- SPDX-SnippetEnd -->

Start `irb -r ./hear.rb`, and change one thing at a time:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
# In irb
kick = Foley::Kick.new(pitch: 48.0, sweep: 110.0, snap: 28.0, decay: 9.0, length: 0.5)
hear kick
hear kick.with(decay: 5.0)
hear kick.with(decay: 5.0, sweep: 200.0)
```
<!-- SPDX-SnippetEnd -->

The `peak` plays everything at the same height, which is good for comparing how two sounds are made. To compare how loud they are, take it out, and turn your volume down first.

## Hear a part of a mix

`only` picks strips, and `with(seconds:)` cuts the end off:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
# In irb
hear desk.only(:drums, :bass)
hear desk.with(seconds: 4.0)
```
<!-- SPDX-SnippetEnd -->

To hear a stretch from the middle, add this to `hear.rb`. It renders up to the end of the stretch, and keeps the last part, so `hear stretch(desk, 12.0, 16.0)` plays 4 seconds:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
# The clips of `desk` from `from` seconds to `to`.
def stretch(desk, from, to)
  desk.with(seconds: to).record(TAKE).map { Foley::Clip.new(it.levels.drop(TAKE.round(from))) }
end
```
<!-- SPDX-SnippetEnd -->

## Look at a sound

A picture shows what's hard to hear, such as a click or a low rumble. [Audacity](https://www.audacityteam.org) opens the files, and shows a sound's shape and its spectrogram.
