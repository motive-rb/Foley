<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# Loudness and peaks

Two files both reach the very top of what a file can hold, and one of them is four times as loud as the other. This page is about how that can be, and about the three numbers that people use for how loud a sound is.

## Peaks

A digital sound is a list of numbers, and there's a largest one. In Foley, it's 1, or full scale. A file can't hold more than that. The top of the wave is sliced off flat, with sharp corners, which you hear as crackle.

So everybody who mixes keeps an eye on the peak, the highest level in the file. But the peak lasts for one moment, and says very little about what you hear. A single hand clap in ten seconds of silence can have the same peak as ten seconds of a brass band.

## Loudness

What we call loud is closer to an average, of how much power there is over time. It isn't a plain average, though, and it took the broadcasters of the world until 2006 to agree on one, in a standard called ITU-R BS.1770. It has two ideas in it.

**Ears don't hear all pitches alike.** They're at their best around 3,000 hertz, where speech has its consonants, and poor at low notes. So the standard weighs a sound as ears do before it measures. A tone at 50 hertz has to carry much more power than one at 3,000 to come out as loud. By this measure, two sines with the same level are 8 LUFS apart.

**Silence doesn't make music quieter.** If a film has an hour of whispers and one explosion, how loud is it? An average over all of it would fall with each pause. So the standard cuts the sound into short blocks, and leaves out those that are far below the rest.

The result is in LUFS, where 0 is about as loud as a file can be, and most music is between -16 and -8. A difference of 1 is a difference of 1 decibel, which you'd only notice side by side. A difference of 10 is about twice as loud, to most people.

## Why services ask for a number

When every song had only a ceiling to stay under, there was a way to win. Press down the peaks, turn everything up to fill the space, and your song is louder than the next one at the same peak. Through the 1990s and 2000s, records got louder and flatter, until there was little left of the difference between a verse and a chorus. People called it the loudness war.

Services ended it by measuring each song and turning it up or down to one loudness. Now there's nothing to win. A song that was pressed flat to be loud gets turned down, and it's left flat and no louder than its neighbors.

That's a good reason not to fight for loudness in your work. If a service will set the loudness anyway, you may as well keep the drums.

## Between the samples

There's a third number. A file has samples, and a speaker needs a smooth curve, so a player draws one through them. The curve can go higher than any sample that it passes through, as a path over a hill can be higher than any of the places where you stopped to measure.

For a low note, the difference is nothing. For something bright, it can be large. Foley's white noise has no sample above full scale, and a player makes over 5 decibels more of it. A mix whose loudest sample is just below the ceiling can still crackle on someone's phone.

So Foley measures the curve. That's what [`Level#peak`](https://foley.setdef.com/docs/latest/Foley/Level.html#method-i-peak) is, and what a [`Wave`](https://foley.setdef.com/docs/latest/Foley/Wave.html)'s `peak:` goes by. `loudest:` goes by the samples, which is what many programs mean by a peak. It's there for when you need exactly that, and it's rarely what you want.

And that's why so many targets say -1 rather than 0. Players differ a little in how they draw the curve, and turning a file into an MP3 or a video moves it again. One decibel is room for both.

## Turning up, and pressing down

There are two ways to make a mix louder.

**Turn all of it up by one amount.** Nothing about the mix changes but its volume. You can go on until the highest peak reaches the ceiling, and no further. A `peak:` does this.

**Hold the peaks down, and turn up the rest.** Now you can go further. Around each peak that would pass the ceiling, the whole mix dips for a moment, and you don't hear the dip as such. This is what a limiter does, and it's how [`Level#reaching`](https://foley.setdef.com/docs/latest/Foley/Level.html#method-i-reaching) [gets to the number that you ask for](../how-to/reach-a-loudness.md).

The second has a price. What you hold down is the difference between loud and quiet, and that difference is the drama. In music that's dense already, you can take a few decibels from it, and nobody minds. In a scene, it can be the whole point. A knock at the door is frightening because the room was so quiet. Bring that scene to the loudness of a pop song, and the knock can't get any louder, so the quiet comes up to meet it.

So a target is right for things that play side by side: songs in a list, or episodes of a show. For a sound effect or a scene, which will be mixed again, or has silence in it that means something, leave that distance alone.
