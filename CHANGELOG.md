# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.0.0] - 2026-12-31

### Changed

- From this release on, a breaking change raises the major version.

## [0.11.2] - 2026-12-31

### Changed

- The harmonics of a `Foley::Horn` and a `Foley::Mouth` don't all get louder and quieter together: each also moves a little by itself, and the higher ones move more. With a `human` of 0, both are as they were.

## [0.11.1] - 2026-12-31

### Added

- `Foley::Mouth` sings vowels, for people, animals, and machines: `Foley::Mouth.new(pitch: { 0.0 => 110.0, 0.6 => 165.0 }, vowel: { 0.0 => :ah, 0.8 => :oo }, attack: 0.05, release: 0.2, length: 1.5)`. The pitch and the vowel each go along points, and one vowel glides into the next. A smaller `size` is a smaller animal, and `rough` makes it growl, from 0 to 1. It's as human as a `Foley::Horn`, and takes a `Foley::Shake` too.

### Changed

- An error or a console that shows a `Foley::Clip`, or anything with one in it, is short: it says how many samples the clip has, and leaves out the levels. Give an Array of clips, such as `Foley::Desk#record` returns, where one sound goes, and the error says to play each, or to mix them with `Foley::Clip.mix`.

## [0.11.0] - 2026-12-30

### Added

- `Foley::Shake`: how wide, how fast, and how soon a player shakes a note. Give it to a `Foley::Horn` as its `shake`: `horn.with(shake: Foley::Shake.new(width: 25.0, speed: 5.5, after: 0.4))`. No two turns of it are alike, and the note gets louder and brighter with it.

### Changed

- **Breaking:** `Foley::Horn` sounds as if someone plays it. Its high tones come in after its low ones and die before them, it finds its pitch in the first moments, there's a little breath in it, and its pitch, loudness, and brightness wander. Each player of a section starts, stops, and wanders alone, and some are brighter than others. The seed and the variation choose how, so give each note of a tune a different variation. `human` says how much of this there is: 1 unless you give it, and 0 for the exact note that a horn was, as in `horn.with(human: 0)`.

## [0.10.3] - 2026-12-30

### Added

- `Foley::Level#reaching` brings a mix to the loudness that a service asks for, with its peaks held down: `Foley::Level.of(clips, rate: 48_000).reaching(-14.0, peak: -1.0)` returns clips that measure -14 LUFS, with nothing played above -1 dBTP. It turns the whole mix down smoothly around each peak that would pass that, and raises `ArgumentError` when the clips can't get there.
- `Foley::Horn` holds a note that gets brighter and duller with its `breath`, which can move, as its `pitch` can. Its harmonics are a list of loudnesses, so it's a horn, a reed, a bowed string, an organ, a sawtooth, or a square. With `players`, it's a section, each a little out of tune: `Foley::Horn.new(pitch: 220.0, harmonics: [1.0, 0.8, 0.5, 0.3], breath: 0.8, attack: 0.05, release: 0.1, length: 3.0, players: 5, cents: 25.0)`.
- Foley is on RubyGems.org: run `gem install foley`, or `bundle add foley` in a project with a `Gemfile`.
- `Foley::Twang`: a plucked string, by how bright it is, how far along the string it's plucked, and how many seconds it rings: `Foley::Twang.new(pitch: 196.0, bright: 0.9, place: 0.2, ring: 1.5, length: 3.0)`. Its higher tones die sooner than its lower ones, it's in tune to within a tenth of a cent, and each variation starts a little differently. `Foley::Pluck` stays as it is, a softer sound of two tones that fall together.
- `Foley::Resonance`: a pitch at which a body rings by itself, with a loudness and a sharpness. Give a `Foley::Twang` a list of them as its `body`, and the same string becomes another instrument: `string.with(body: [Foley::Resonance.new(102.0, 0.6, 12.0), Foley::Resonance.new(193.0, 0.5, 15.0)])`.

## [0.10.2] - 2026-12-30

### Added

- `Foley::Wave.new(clips, rate: 48_000, peak: -1.0)` turns the whole file up or down so that the highest level played, between the samples too, is at -1 dBTP, as `Foley::Level#peak` measures it. Use it in place of `loudest:`, which counts the samples alone, so that a player doesn't distort bright sounds. Giving both raises `ArgumentError`.

## [0.10.1] - 2026-12-30

### Changed

- `Foley::Level#peak` gives the same number sooner: a minute of mixed music takes about 1 second, where it took 14, and 2 seconds of stereo noise take 0.2 seconds, where they took 4.4.

## [0.10.0] - 2026-12-30

### Added

- An instrument that you write needs only a `length` in seconds and a `level` at each time, and one with noise a `source` too. `Foley::Desk#play`, `Foley::Clip.record`, `Foley::Sound#over`, and `Foley::Sound#followed_by` take it without anything of Foley's in its class. The interfaces `Foley::_Instrument` and `Foley::_NoisyInstrument` say what it has to have, so a type checker refuses a class that doesn't.
- `Foley::Sound.of` gives your instrument the methods of a sound, such as `through`, `shaped`, and `varied`, without including anything in its class.
- A sound can follow how loud another one is. `Foley::Clip#following` makes a `Foley::Follower`, a setting that moves with the clip's loudness, between two numbers that you choose: `wind.through(Foley::Filter.new(:lowpass, thunder.following(over: 0.05, rate: 48_000).between(300.0, 4_000.0), 0.7))`. Give it wherever Foley takes a setting that moves, such as a gain, a pan, or a strip's `dips`.

### Changed

- **Breaking:** The interfaces `_Timed` and `_Noisy` are `_Instrument` and `_NoisyInstrument`. If your signatures name one, write its new name. The modules `Foley::Timed` and `Foley::Noisy` are as they were.
- **Breaking:** In the signatures, the `sound` of a `Foley::Play` can be an `_Instrument` or a `_NoisyInstrument`, which don't have a `voice`. Where a type checker refuses `play.sound.voice(take)`, write `Foley::Sound.of(play.sound).voice(take)`.
- `Foley::Clip.record` raises `TypeError` for what isn't a sound, as `Foley::Desk#play` does. It raised `NoMethodError`.

## [0.9.2] - 2026-12-30

### Added

- `Foley.hertz` takes a note's name in scientific pitch notation as well as its MIDI number: `Foley.hertz("Eb4")` is `Foley.hertz(63)`. Text that isn't a name raises `ArgumentError`, and what's neither a number nor text raises `TypeError`.

## [0.9.1] - 2026-12-30

### Fixed

- A pitch that falls in no time is at its end from the start, and one that never falls stays where it starts: a `Foley::Thump` with a `glide` of 0, and a `Foley::Kick` with a `snap` of 0 or `Float::INFINITY`. Their levels weren't numbers, and writing them to a `Foley::Wave` raised an error.
- `Foley::Curve.fall` with a `tau` of 0, and `Foley::Curve.decay` with a `rate` of `Float::INFINITY`, are 0 from the start. A sound built with one of them, such as a `Foley::Burst` with a `fall` of 0, is silent, and writing it to a `Foley::Wave` raised an error.

## [0.9.0] - 2026-12-28

### Changed

- **Breaking:** How long a `Foley::Ringer` rings is its `ring`, in seconds, as a bell's is: write `ring:` where you wrote `decay:`, and read `ringer.ring`. `Foley::Ringer.new` with its four numbers in order works as before, and the sound is the same.

## [0.8.0] - 2026-12-28

### Changed

- The signatures take an Integer wherever they take a number, a time, or a length, so a type checker accepts `desk.play(:bass, note, at: 2)`. What your own `at`, `length`, or `level` answers can be an Integer too.
- **Breaking:** How long a bell's tones ring is its `ring`, in seconds, as a `Foley::Metal`'s is: write `Foley::Bell.new(..., ring: 1.4)` where you wrote `decay: 1.4`, and read `bell.ring`. The sound is the same.
- **Breaking:** What a value answers is a Float, even when you gave it an Integer: after `desk.play(:pad, sound, at: 2)`, the play's `at` is `2.0`. Values made with `2` and `2.0` are equal, and count as one in a Hash. What counts things, such as a rate, a seed, or a place in a clip, stays an Integer. If you show or serialize a value's numbers, a whole one now has its `.0`.

### Fixed

- `Foley::Curve.rise`, `fall`, and `release` divide whole numbers as they divide Floats. `Foley::Curve.fall(1, 2)` answered what `Foley::Curve.fall(1.0, 1.0)` does.

## [0.7.0] - 2026-12-28

### Changed

- **Breaking:** A `Foley::Filter` of a kind that Foley doesn't have, such as `:lowpas`, and a `Foley::Tone` of a wave that it doesn't have raise `ArgumentError` where you make them, which lists what there is. They raised `KeyError` when you recorded, so if you rescue that, rescue `ArgumentError` where you make them.
- **Breaking:** The signatures list the kinds of a filter and the waves of a tone, so a type checker refuses any other, a `Symbol` that could be anything included.
- **Breaking:** `Foley::Fader` is private, since nothing in Foley takes one. Give a play or a strip its `gain`, and a play its `pan`.
- `Foley::Level.of` is how to make a level. `Foley::Level.new` is no longer in the signatures or the reference.
- **Breaking:** The take comes last, as in `Foley::Clip.record(sound, take)`. Write `clip.faded(0.5, take)` where you wrote `clip.faded(take, 0.5)`, and `Foley::Clip.mix(clips, take, at: starts)` where you wrote `Foley::Clip.mix(take, clips, at: starts)`.
- **Breaking:** To scale a file by its loudest sample, write `Foley::Wave.new(clips, rate: 48_000, loudest: -1.0)` where you wrote `peak: -1.0`. The samples are the same. What's played can be louder than that sample by a few decibels, and a "peak" in Foley is what's played, as `Foley::Level#peak` measures it.

## [0.6.0] - 2026-12-28

### Changed

- **Breaking:** The methods and constants that are there only for Foley's own parts are no longer in the signatures or the reference, such as `Strip#dip`, `Desk#unheard`, an instrument's `sounding`, `Sound.check`, and `Filter::KINDS`. If you call one, take it out. The constants are private now.
- **Breaking:** Foley's inner classes and modules are private, so naming one raises `NameError`. These are left:
  - For making and mixing: `Take`, `Desk`, `Strip`, `Play`, `Room`, `Filter`, `Fader`, `Master`, `Clip`, `Wave`, and `Level`.
  - The instruments: `Air`, `Bass`, `Bell`, `Burst`, `Crash`, `Hat`, `Hit`, `Kick`, `Metal`, `Pad`, `Pluck`, `Puff`, `Scrape`, `Slide`, `Swish`, `Thump`, and `Tone`, with `Partial`.
  - For an instrument, a filter, or a room of your own: `Sound`, `Timed`, `Noisy`, `Voice`, `WhiteNoise`, `Hiss`, `Curve`, `Ringer`, `Biquad`, `Gains`, `Delay`, `Comb`, `Allpass`, and `Reverberator`.
  - The interfaces `_Sound`, `_Timed`, `_Noisy`, `_Moving`, `_Level`, and `_Change`, and `Foley.hertz` and `Foley.cents`.
- **Breaking:** What `over`, `followed_by`, `delayed`, `backward`, `through`, `shaped`, `varied`, and `landing` answer is a `Sound` in the signatures, which doesn't declare what each was made of, such as `seconds`.
- **Breaking:** `Foley::Instrument` is private. If your class includes it, include `Foley::Sound` instead, and define `voice`: `def voice(take) = Foley::Voice.new(size: take.round(length), level: sounding(take))`.
- The reference is made from the signatures, so it no longer shows the source of Foley's methods.

### Fixed

- An instrument with an `attack` of 0 starts at its loudest. Recording one raised `ArgumentError`, except for a `Foley::Tone`.
- A `Foley::Master` with a `fade_in` or a `fade_out` of 0 starts or ends the mix at once. It raised `ArgumentError` or `ZeroDivisionError`.
- A whole number of seconds, such as `fade_in: 1`, does what `1.0` does. In a `Foley::Master`, it silenced the mix for as long as the fade. A `Foley::Tone` was silent for all of its `attack`, or never died away when the `attack` was 0. The `ring` of a `Foley::Metal` came out too short.

## [0.5.2] - 2026-12-28

### Added

- `Foley::Level#above`: the level of what's left without the notes below a pitch, as on a phone's speaker, which can't play a bass line: `level.above(200.0).loudness`.
- `Foley.cents`: how far out of tune a sound is, in cents above or below the note it should be: `Foley.cents(clip, from: 440.0, rate: 48_000)`. It's `nil` for a sound without a clear pitch, such as noise, a drum, or a chord. Check one note of a tune with `during: 2.0..2.5`.

## [0.5.1] - 2026-12-28

### Added

- `Foley::Level`: how loud a sound is, in LUFS, as broadcasters measure it by [ITU-R BS.1770](https://www.itu.int/rec/R-REC-BS.1770/en), so that you can compare a mix with other programs' numbers, and with what a service asks for: `Foley::Level.of(desk.record(take), rate: 48_000).loudness`. Ask about a stretch with `loudness(during: 12.0..14.5)`, and about one strip by recording it alone, with `desk.only(:bass).record(take)`. Silence is `-Float::INFINITY`.
- `Foley::Level#peak`: the highest level that's played, in dBTP, between the samples too, where a bright sound can go 2 decibels past its loudest sample and distort. Give it a stretch as you give `loudness` one.

## [0.5.0] - 2026-12-28

### Changed

- **Breaking:** To play one sound after another, write `creak.followed_by(thud)` where you wrote `creak.then(thud)`. A sound's `then` is the one that every Ruby object has: it takes a block, not a sound.
- **Breaking:** A setting that moves, and a sound of a class that you write, can't be a `BasicObject`. Foley finds its `at` or its `voice` with `public_method`, which a `BasicObject` lacks.

### Fixed

- A `gain`, `pan`, `share`, `dips`, `pitch`, `q`, or `level` that's neither a number nor anything that answers `at(time)`, such as `nil` or `"0.8"`, raises `TypeError` where you give it, with the setting's name and what you gave. Before, the mistake surfaced when you recorded, as an error that didn't say where it was.
- Putting something that isn't a sound on a desk, or into a sound made of others, such as `air.over(nil)`, raises `TypeError` there.
- A filter that isn't a `Foley::Filter`, such as `air.through(nil)` or a strip's `filter: "low"`, raises `TypeError` where you give it, to a sound, a strip, or an instrument. A strip still takes `filter: nil` for none.
- A time that isn't a number, given as a play's `at`, to `delayed`, or to `landing`, raises `TypeError` there.

## [0.4.3] - 2026-12-27

### Added

- Sounds made of other sounds: `burst.over(hit)` plays two at once, `creak.then(thud)` plays one after the other, `thud.delayed(0.2)` starts later, `crash.backward` plays from its end to its start, `music.through(filter)` goes through a `Foley::Filter`, `hush.shaped(rising)` gets louder and quieter by a level that can move, and `burst.varied(1)` has other noise, so that two bursts in a layer don't add up to one louder burst. Each is a sound too, and still a description. Play it on a desk, record it into a clip, make another sound of it, or compare it with another. Every instrument and clip has these methods, and including `Foley::Sound` puts them in a sound class that you write.
- A sound can land on its cue by another moment than its start, as scissors do whose blades meet a tenth of a second in: `snip = slide.then(blades).landing(0.11)`. Then `desk.play(:effects, snip, at: 3.5)` starts the snip early enough for the blades to meet at 3.5, and a strip that dips under it is at its lowest there. Whatever you make of the snip still lands by the same moment, a clip of it included, unless you delay it.
- `Foley::Air`: steady noise, for as long as you ask, to make wind, rain, or the hush of a room from: `Foley::Air.new(length: 30.0).through(Foley::Filter.new(:lowpass, 400.0, 0.7)).shaped(rising)`.

## [0.4.2] - 2026-12-27

### Added

- A play's gain and its pan can move while the sound plays, by the time since it began, as a filter's settings can. A bird's call can cross with the bird: `desk.play(:birds, call, at: 3.0, pan: crossing)`.
- `Foley::Fader#at`: a fader whose gain or pan moves, as it is at a time.
- A strip's gain, its share, and its dips can move too, by the time since the mix began. Music can turn down for a voice: `desk.strip(:music, gain: under_the_voice)`.
- `Foley::Strip#at`: a strip whose settings move, as it is at a time, and its filter with it.

## [0.4.1] - 2026-12-27

### Added

- A `Foley::Filter` can move while a sound plays. Its pitch and its `q` can each be a number, as before, or anything that answers `at(time)` with one, such as a tween from [DopeSheet](https://github.com/motive-rb/DopeSheet). Foley asks for the number every 5 milliseconds, and moves smoothly in between.
- `Foley::Filter#at`: a filter that moves, as it is at a time.

## [0.4.0] - 2026-12-27

### Added

- `Foley::Desk#strip?`: whether a desk has a strip.

### Changed

- **Breaking:** Recording a desk raises `KeyError` when a strip dips under one that the desk doesn't have, and `ArgumentError` when a strip has `dips` and not `under`. Either strip was recorded without its dips, and nothing said why. If a strip dips under one that nothing plays on, put that one on the desk too: `desk.strip(:kick)`.

## [0.3.3] - 2026-12-27

### Added

- A desk's strip can dip each time another strikes, as a bass does under a kick: `desk.strip(:bass, dips: 0.6, under: :kick)`. `recovery` is how many seconds it takes to come back, 0.25 unless you say. With `only`, it still dips when the other strip is left out.
- `Foley::Desk#strikes`: when each play on a strip starts, in seconds.
- `Foley::Desk.new(stop:)` stops a mix dead at a time, echoes included. It is silent from there to its end.

## [0.3.2] - 2026-12-27

### Added

- A desk's strip can have a `filter`, a `Foley::Filter` that everything played on it goes through: `desk.strip(:bass, filter: Foley::Filter.new(:lowpass, 400.0, 0.707))`.
- `Foley::Filter#apply`: a clip through a filter.

## [0.3.1] - 2026-12-27

### Added

- `Foley::Desk.new(room:)` puts a `Foley::Room` around a mix, and each strip's `share` is how much of it echoes there: all of it, unless you say.

## [0.3.0] - 2026-12-27

### Added

- `Foley::Desk`: a mix as a value. Put sounds on its strips with `play`, at a time in seconds, with a gain, a pan, and a variation; turn a whole strip up or down with `strip`; hear some strips alone with `only`; and render the left and the right with `record`. You can read and compare its strips and plays.

### Changed

- **Breaking:** A `Foley::Fader` in the middle leaves a sound as loud as it was, where it turned each side down to 0.707. A sound panned all the way to one side comes out 3 decibels louder than it did. To keep a stereo mix as loud as it was, multiply each gain by `Math.sqrt(0.5)`.

### Removed

- **Breaking:** `Foley::Track`. Play each sound on a `Foley::Desk`, at a time in seconds in place of a sample. For a mix in one channel, take either side of a desk whose plays are all in the middle.

## [0.2.0] - 2026-12-27

### Added

- `Foley::Take#varied`: a take in which every sound has other noise, the same each time for the same number. Record each play of a sound that repeats in a different variation, `Foley::Clip.record(hat, take.varied(3))`, since sixteen hats exactly alike sound like a machine.
- `Foley::Take#stream`: the random numbers that one sound draws.

### Changed

- **Breaking:** A sound's noise depends on its class and the seed, and on nothing else in the mix, so a change to one sound leaves every other as it was. Every sound with noise in it comes out different, once, and a sound played twice is the same twice.
- **Breaking:** `Foley::WhiteNoise.new` and `Foley::Hiss.new` take the sound that draws from them, then the take.
- `Foley::Take#random` holds random numbers for your choices alone. No sound of Foley's draws from it.

### Removed

- **Breaking:** `Foley::Take#noise`. In a sound class you write, make a `Foley::WhiteNoise.new(self, take)` in `voice`, and draw from it.

## [0.1.3] - 2026-12-27

### Fixed

- `Foley::Wave` with a `peak:` keeps the shape of a mix louder than full scale, and puts its loudest sample on the peak. It cut the levels past full scale flat before it turned them down, so the sound was distorted and too quiet. `Foley::Pcm#pack` likewise applies its gain before it cuts.
- `Foley::Wave` with a `peak:` above 0 cuts what goes past full scale. Those samples came out wrong, many with the opposite sign.
- `Foley::Wave` writes a silent mix with a `peak:` as silence. It raised `FloatDomainError`.

## [0.1.2] - 2026-12-27

### Fixed

- `Foley::Track#add` and `Foley::Clip.mix` drop whatever part of a sound lands before the start of a mix. A sound added at a negative sample was heard at the end of the mix, or raised an error.

## [0.1.1] - 2026-12-27

### Changed

- The gem's homepage is <https://github.com/motive-rb/Foley>.

## [0.1.0] - 2026-12-22

### Added

- `Foley::Take`: a sample rate and a seeded stream of random numbers, so that the same sounds, rendered in the same order, give the same samples.
- `Foley::Clip`: recorded samples that you can fade, scale, normalize, and mix with other clips.
- `Foley::Track`: a mono or stereo mix, with a `Foley::Fader` for each sound's gain and equal-power pan.
- `Foley::Wave`: 16-bit WAVE files, scaled to a peak in decibels if you ask.
- `Foley::Tone`: a sine, triangle, square, or noise that glides between two frequencies.
- A band's instruments: `Foley::Kick`, `Foley::Hit` (a snare drum or a key's click), `Foley::Hat`, `Foley::Crash`, `Foley::Bass`, `Foley::Pluck`, `Foley::Pad`, and `Foley::Bell`, with `Foley::Partial` for overtones and `Foley.hertz` for a MIDI note's frequency.
- Instruments for impacts and movement: `Foley::Burst`, `Foley::Puff`, `Foley::Slide`, `Foley::Swish`, and `Foley::Scrape`, made of filtered noise, and `Foley::Thump` and `Foley::Metal`, made of sines.
- `Foley::Filter`: the lowpass, highpass, and bandpass filters of Robert Bristow-Johnson's Audio EQ Cookbook.
- `Foley::Room`: a stereo reverb.
- `Foley::Master` and `Foley::Clip#mastered`: a fade in, a fade out, and a soft clip for a finished mix.

[Unreleased]: https://github.com/motive-rb/Foley/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/motive-rb/Foley/releases/tag/v1.0.0
[0.11.2]: https://github.com/motive-rb/Foley/releases/tag/v0.11.2
[0.11.1]: https://github.com/motive-rb/Foley/releases/tag/v0.11.1
[0.11.0]: https://github.com/motive-rb/Foley/releases/tag/v0.11.0
[0.10.3]: https://github.com/motive-rb/Foley/releases/tag/v0.10.3
[0.10.2]: https://github.com/motive-rb/Foley/releases/tag/v0.10.2
[0.10.1]: https://github.com/motive-rb/Foley/releases/tag/v0.10.1
[0.10.0]: https://github.com/motive-rb/Foley/releases/tag/v0.10.0
[0.9.2]: https://github.com/motive-rb/Foley/releases/tag/v0.9.2
[0.9.1]: https://github.com/motive-rb/Foley/releases/tag/v0.9.1
[0.9.0]: https://github.com/motive-rb/Foley/releases/tag/v0.9.0
[0.8.0]: https://github.com/motive-rb/Foley/releases/tag/v0.8.0
[0.7.0]: https://github.com/motive-rb/Foley/releases/tag/v0.7.0
[0.6.0]: https://github.com/motive-rb/Foley/releases/tag/v0.6.0
[0.5.2]: https://github.com/motive-rb/Foley/releases/tag/v0.5.2
[0.5.1]: https://github.com/motive-rb/Foley/releases/tag/v0.5.1
[0.5.0]: https://github.com/motive-rb/Foley/releases/tag/v0.5.0
[0.4.3]: https://github.com/motive-rb/Foley/releases/tag/v0.4.3
[0.4.2]: https://github.com/motive-rb/Foley/releases/tag/v0.4.2
[0.4.1]: https://github.com/motive-rb/Foley/releases/tag/v0.4.1
[0.4.0]: https://github.com/motive-rb/Foley/releases/tag/v0.4.0
[0.3.3]: https://github.com/motive-rb/Foley/releases/tag/v0.3.3
[0.3.2]: https://github.com/motive-rb/Foley/releases/tag/v0.3.2
[0.3.1]: https://github.com/motive-rb/Foley/releases/tag/v0.3.1
[0.3.0]: https://github.com/motive-rb/Foley/releases/tag/v0.3.0
[0.2.0]: https://github.com/motive-rb/Foley/releases/tag/v0.2.0
[0.1.3]: https://github.com/motive-rb/Foley/releases/tag/v0.1.3
[0.1.2]: https://github.com/motive-rb/Foley/releases/tag/v0.1.2
[0.1.1]: https://github.com/motive-rb/Foley/releases/tag/v0.1.1
[0.1.0]: https://github.com/motive-rb/Foley/releases/tag/v0.1.0
