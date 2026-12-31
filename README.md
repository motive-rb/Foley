<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# Foley

Sound effects, voices, and music, written in Ruby.

[![Gem](https://img.shields.io/gem/v/foley?color=5B3FA8)](https://rubygems.org/gems/foley) [![Tests](https://img.shields.io/github/actions/workflow/status/motive-rb/Foley/checks.yml?branch=trunk&label=tests)](https://github.com/motive-rb/Foley/actions/workflows/checks.yml?query=branch%3Atrunk) [![Downloads](https://img.shields.io/gem/dt/foley?color=5B3FA8)](https://rubygems.org/gems/foley) [![License: AGPL-3.0-or-later](https://img.shields.io/badge/license-AGPL--3.0--or--later-5B3FA8)](#license) [![Dependencies: 0](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Frubygems.org%2Fapi%2Fv1%2Fgems%2Ffoley.json&query=%24.dependencies.runtime.length&label=dependencies&color=5B3FA8)](#installation)  
[![Ruby 4.0 or later](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fraw.githubusercontent.com%2Fmotive-rb%2FFoley%2Ftrunk%2Ffoley.gemspec&search=required_ruby_version%20%3D%20%22%3E%3D%20%28.*%29%22&replace=%241%2B&label=Ruby&color=CC342D&logo=ruby&logoColor=white)](#compatibility) [![Platforms: Linux, macOS, Windows](https://img.shields.io/badge/platforms-Linux%20%7C%20macOS%20%7C%20Windows-5B3FA8)](#compatibility) [![Docs](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Ffoley.setdef.com%2Fdocs%2Fllms.txt&search=v%5Cd%2B%5C.%5Cd%2B%5C.%5Cd%2B&label=docs&color=1d4ed8&logo=readthedocs&logoColor=white)](https://foley.setdef.com/docs/) [![For agents: llms.txt](https://img.shields.io/badge/for%20agents-llms.txt-6d28d9?logo=markdown&logoColor=white)](https://foley.setdef.com/docs/llms.txt)  
[![Forum: Discussion](https://img.shields.io/badge/forum-discussion-5865F2.svg?logo=discourse)](https://forum.setdef.com/tags/c/motive/22/discussion) [![Forum: Bug Reports](https://img.shields.io/badge/forum-bug_reports-4954d5.svg?logo=discourse)](https://forum.setdef.com/tags/c/motive/22/bug) [![Forum: Announcements](https://img.shields.io/badge/forum-announcements-3b44ac.svg?logo=discourse)](https://forum.setdef.com/tags/c/motive/22/announcement) [![Certified Shovelware](https://justin.searls.co/img/shovelware.svg)](https://justin.searls.co/shovelware/)

Foley is a Ruby gem for the sounds in your game, app, or video. You describe a laser, a bouncing ball, or a bass line in a few lines of Ruby, and Foley turns the description into a WAVE file. When a sound isn't right, change a number and run the program again. If you can write Ruby, you can start, even if you've never worked with sound.

## How Foley compares

- **The exact sound you want.** On [Freesound](https://freesound.org/), you search until somebody else's door is close enough, and you often owe its author credit. With Foley, you make the door, you decide how heavy it is and how much it creaks, and it's yours to sell.
- **More than bleeps.** [jsfxr](https://sfxr.me/) makes 8-bit effects. Foley makes those, and footsteps, thunder, guitars, horns, and a voice that sings, and puts them all in a room that echoes.
- **Players who breathe.** [RubyDSP](https://github.com/cichrrad/rubyDSP) gives you sine, square, and sawtooth waves, and white noise. Foley gives you a horn section: each player comes in at a slightly different moment and drifts a little out of tune, with breath in the note.
- **A build step, not a performance.** With [Sonic Pi](https://sonic-pi.net/), you press Record and wait while your music plays. With Foley, `rake` writes your sound files, on your computer or on a CI server without speakers.
- **The same file, byte for byte.** The same code makes the same file every time, on Linux, macOS, and Windows. Change one sound in a mix, and the samples of all the others stay the same.

## A first sound

This program makes the sound of a laser. Save it as `laser.rb`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "foley"

laser = Foley::Tone.new(wave: :square, from: 1600, to: 100, length: 0.3, attack: 0.002)

take = Foley::Take.new(rate: 48_000, seed: 42)
clip = Foley::Clip.record(laser, take)
File.binwrite("laser.wav", Foley::Wave.new([clip], rate: 48_000).encoded)
puts "laser.wav: #{take.time(clip.size)} seconds"
```
<!-- SPDX-SnippetEnd -->

Run it with `ruby laser.rb`, and it prints:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
laser.wav: 0.3 seconds
```
<!-- SPDX-SnippetEnd -->

Open `laser.wav` in a media player. You hear a buzz whose pitch falls from 1,600 hertz to 100. Change `to: 100` to `to: 4000` and run the program again, and it sounds like a power-up.

`Tone` is one of Foley's instruments, and `laser` is a description with five settings. A sound file is a long list of levels, called samples. The `Take` has the number of samples in each second, here 48,000, and a seed for random noise, which this laser doesn't have, and a snare drum or wind does. `Clip.record` works out the samples, and `Wave` puts them in a file.

## Compatibility

| | Works with |
| - | - |
| Ruby | 4.0 or later |
| Operating system | Linux, macOS, or Windows |
| File format | 16-bit WAVE, with one channel or more, at the sample rate that you choose |

Foley doesn't play sounds. A media player, a game library, or a video editor plays its files. It can't read sound files either, but it can [mix the samples that another gem reads](docs/how-to/use-a-recording.md). Its voices sing vowels and growl, and can't say words.

Foley works out each sample in Ruby, so a longer mix takes more time to make, and so does one with more sounds at once. A few drums take less time to make than to play. For a long mix with many held notes, see [how to render faster](docs/how-to/render-faster.md).

## Installation

In a project with a `Gemfile`, run:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
bundle add foley
```
<!-- SPDX-SnippetEnd -->

For a script without a `Gemfile`, run:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
gem install foley
```
<!-- SPDX-SnippetEnd -->

Foley doesn't depend on any other gem.

## Usage

### Build a sound from others

Foley doesn't have a bouncing ball, so this program builds one. A bounce is a thud with a slap over it, and a loop plays 12 of them, closer and closer together, each quieter than the last. Save it as `ball.rb`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "foley"

thud = Foley::Thump.new(pitch: 140, drop: 0.3, glide: 0.02, fall: 0.05, attack: 0.001, length: 0.3)
slap = Foley::Burst.new(filter: Foley::Filter.new(:bandpass, 1200, 0.8), attack: 0.0005, fall: 0.008, length: 0.05)
bounce = thud.over(slap)

room = Foley::Room.new(feedback: 0.85, damping: 0.4, spread: 23, tail: 0, level: 0.15)
desk = Foley::Desk.new(seconds: 4, room:)
time = 0.2
12.times do |index|
  desk = desk.play(:ball, bounce, at: time, gain: 0.8**index, variation: index)
  time += 0.7 * (0.8**index)
end

take = Foley::Take.new(rate: 48_000, seed: 42)
File.binwrite("ball.wav", Foley::Wave.new(desk.record(take), rate: 48_000, peak: -1).encoded)
puts "ball.wav: #{desk.plays.size} bounces"
```
<!-- SPDX-SnippetEnd -->

`ruby ball.rb` prints:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
ball.wav: 12 bounces
```
<!-- SPDX-SnippetEnd -->

`over` plays two sounds at once. Every sound also has `followed_by`, to put one after another, `through`, to filter it, and `backward`.

A `Desk` is a mix. Each sound plays at a time in seconds, on a strip, which is a group with a name, here `:ball`. You can turn up, filter, or echo everything on a strip together. `play` doesn't change the desk. It returns another desk with the sound on it, so write `desk = desk.play`, as here.

The slap is noise, and each `variation` of a sound has other noise, so no two bounces are quite alike. With a `peak` of -1, Foley turns the whole mix up or down until its highest moment is 1 decibel below the most that a file can hold.

### Build the files for a project

If you make your sound files ahead of time, you can ship only the files, and your program doesn't need Foley, or Ruby, when it runs. In a project with [Rake](https://ruby.github.io/rake/), keep the descriptions in one file, `sounds.rb`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "foley"

LASER = Foley::Tone.new(wave: :square, from: 1600, to: 100, length: 0.3, attack: 0.002)
```
<!-- SPDX-SnippetEnd -->

Then add a task to your `Rakefile` that writes the sound to `assets/laser.wav`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
directory "assets"

file "assets/laser.wav" => ["assets", "sounds.rb", "Gemfile.lock"] do |task|
  require_relative "sounds"
  clip = Foley::Clip.record(LASER, Foley::Take.new(rate: 48_000, seed: 42))
  File.binwrite(task.name, Foley::Wave.new([clip], rate: 48_000).encoded)
end

task sounds: "assets/laser.wav"
```
<!-- SPDX-SnippetEnd -->

Run `bundle exec rake sounds` before you start or package your program. Rake writes the file again only after you change `sounds.rb`, or `Gemfile.lock` changes, as it does when you upgrade Foley. [How to use sounds in a game or an app](docs/how-to/use-sounds-in-a-program.md) goes on from here, with several files, loops, and samples handed straight to an audio library.

### Upgrade

An instrument can sound different in another version of Foley. Bundler keeps your project on the version in `Gemfile.lock` until you run `bundle update foley`. Before you do, read [the changelog](CHANGELOG.md), and afterward, listen to your sounds again. [How to catch a change in a sound](docs/how-to/catch-a-change.md) has a test that fails for each sound that isn't what it was.

## Documentation

- [Tutorials](docs/tutorials/README.md): two lessons for people who are new to audio. In the first you make a beat, and in the second you put sound to a scene.
- [How-to guides](docs/how-to/README.md): one job each, such as [making common sound effects](docs/how-to/make-sound-effects.md), [hearing a sound while you work on it](docs/how-to/hear-a-sound.md), or [writing an instrument](docs/how-to/write-an-instrument.md).
- [Reference](docs/reference/README.md): tables of the instruments, the units, and the settings that can move while a sound plays, and a list of Foley's terms beside those of other audio programs.
- [API reference](https://foley.setdef.com/docs/latest/Foley.html): every class and method, with its types, its defaults, and the errors that it raises.
- [Explanation](docs/explanation/README.md): the ideas behind Foley, such as seeds, cues, and loudness.
- [Changelog](CHANGELOG.md): what's different for you in each release.

The guides in this repository match its newest code. For the release that you have, choose its version at [foley.setdef.com/docs](https://foley.setdef.com/docs/).

## Help and bug reports

Ask questions and report bugs on [the forum](https://forum.setdef.com/c/motive). For a bug, include your versions of Foley and Ruby, your operating system, and a short script that shows the problem. Report a security problem in private, as [the security policy](SECURITY.md) describes.

## Contributing

[CONTRIBUTING.md](CONTRIBUTING.md) has the rules for everyone who changes Foley, people and AI agents alike: tests, commits, code, and documentation.

## License

Foley is under the [GNU Affero General Public License](LICENSE), version 3 or later. The license covers Foley, and not the sounds that you make with it, so you can sell a game that has those sounds in it. If you distribute a program with Foley itself inside, such as one that makes its sounds while it runs, section 5 of the license requires you to put that whole program under the same license.

You can copy the examples on this page and in the documentation without giving credit: they're under [MIT-0](LICENSES/MIT-0.txt). The rest of the text is under [CC BY-SA 4.0](LICENSES/CC-BY-SA-4.0.txt).

## How this was made

I use three words for how code and prose comes to exist. Code or prose I wrote, I typed by hand, with nothing generated. Code or prose I wrought, an AI agent generated while I iterated with it, and I reviewed every change before committing it, so I take responsibility for every diff. Code or prose I requested, an agent built with little or no review from me, in the style of a "dark factory."

Foley's code, tests, and documentation, this README included, were requested. In place of review, the project's rules require each change to pass tests that run every line and branch of the code, a type checker, linters, and limits on how complex the code can be. After each push, GitHub Actions also renders whole mixes on Linux, macOS, and Windows, and fails when a sound isn't the one recorded before. [declare-ai.org](https://declare-ai.org/1.0.0/total.html).
