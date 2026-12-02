# 25. A swapped CD channel routing swaps the frame

A program that swaps the CD channels heard the right one twice, because the image player read a
channel and wrote the same frame back in the same pass. A mono track was stepped two samples per
frame.

The frame is read before it is written now, and the stride is the track's channel count. Offered
upstream in the branch `cdrom-routing-mainai` (head `259e68f5df`, [pull request
6935](https://github.com/joncampbell123/dosbox-x/pull/6935), merged as `3bee9f499f`), on `main-ai`
at `5d9e0d33a`.

## What was wrong

MSCDEX's channel control sends each output channel to a source channel. The per-sample loop read
`samples[pos*2 + out[i]]` and wrote `samples[pos*2 + i]` in the same pass, so with `out[0]=1` and
`out[1]=0` the left sample was overwritten before it was read.

## What the fix changes

Both source channels are copied out of the frame first, then written back scaled and routed. The
routing index is used only for a stereo track.

## The figures

A WAV track whose left channel peaks at 0.25 and its right at 0.75, played with the routing
swapped (`out[0]=1`, `out[1]=0`), the mixer captured to a WAV:

| Build and host | Left peak | Right peak |
| --- | --- | --- |
| unpatched `main-ai`, macOS | 24570 | 24570 |
| the branch, macOS | 24570 | 8194 |
| unpatched `main-ai`, Windows | 24567 | 24567 |
| the branch, Windows | 24570 | 8193 |

Source: the lines are in [results/macos/emulator-defects-cd.txt](../results/macos/emulator-defects-cd.txt) and [results/windows/emulator-defects-cd.txt](../results/windows/emulator-defects-cd.txt); the probe is `bench/fixtures/probes/playcd.asm` with `track.cue` and `track.py`.

Normal routing reads 8194 and 24570 on macOS. On Windows it reads 8193 and 24567.

## What a program can notice

A program that swaps the CD channels hears the swap instead of the right channel twice. The
normal routing is unchanged.

## How to check it

Play the track with the routing swapped and capture the mixer; the probe and its track are under
`bench/fixtures/probes/`.

## What it needs

Nothing.

## What is left

Read, not run: a mono track applies the volume but no routing, which has no meaning with one channel. The
host-drive backends that play through the operating system accept the control and ignore it, as
they did before this change.
