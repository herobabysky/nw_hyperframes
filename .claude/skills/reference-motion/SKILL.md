---
name: reference-motion
description: Rebuild the motion design of a reference video with our own assets. Use whenever the user gives a reference video (a file, a link, "make it like this", "ikut video ni", "follow this style") and wants a video, reel, motion graphic or ad that moves like it. Breaks the reference into shots with ffmpeg, studies each shot's layout, timing, easing and transitions, rebuilds them one by one in HyperFrames using the user's assets, then renders a side-by-side comparison and closes the gap. Run after the /hyperframes skill has set up the project.
---

# reference-motion: learn from a reference, build with our own assets

The method: a good-looking reference video carries all the design decisions
(pacing, layout, easing, transitions, type scale). We don't guess at "make it look
nice". We measure the reference shot by shot, rebuild each shot in code, and
compare until ours holds up next to it. Everything here is free: ffmpeg, Python
and HyperFrames.

## 0. Ground rules

- **Learn the motion, never copy the content.** Copy the timing, structure, easing
  and transition style. Never copy someone else's footage, logo, characters, music
  or exact artwork. Use the user's own assets (or ones resolved with `/media-use`).
- References go in `refs/` (gitignored). Never commit someone else's video.
- One shot at a time. A shot is "done" only after it has been compared with the reference.

## 1. Get the reference

- A local file or upload: use it as it is.
- A link (TikTok, Instagram, YouTube): this container usually can't download
  from those sites. Ask the user to upload the file, or use a connected tool if
  one works. Never claim to have watched a video you couldn't open.

## 2. Break it down

    scripts/study-reference.sh <video> refs/<name>   # 3rd arg: cut threshold, default 0.3

Read the files in this order:
1. `contact.jpg`: every shot on one sheet, with start and end times.
2. `motion/NN.jpg` for each shot: frames 0.25s apart. This is where you see how
   things move: what enters first, from where, the easing (fast-out vs linear),
   overshoot, stagger between items, how the shot leaves.
3. `cuts.txt` and `probe.json`: exact cut times, fps and aspect ratio.
4. `audio.wav`: copy it into a scratch project and run `npx hyperframes beats`
   to see whether the cuts land on beats.
   If cuts are missed (soft fades, whip pans), run again with threshold `0.15`.
   If you get too many shots, raise it to `0.45`.

## 3. Write the shot list

Write `refs/<name>/shots.md` as a table, one row per shot:

| # | start-end | layout (grid, safe zones, focal point) | elements | motion in (easing, duration, stagger) | hold | motion out / transition | type (size, weight, case) | colour role | our asset |

Then, for the whole video: overall pace (average shot length), type system,
colour logic, recurring motifs. Show the user this table before building, so
they can swap assets or skip shots. As a 3/5, they will want to try options
and see what works.

## 4. Rebuild shot by shot

- Match the composition size and fps to `probe.json` (portrait 1080x1920 is the
  default for this studio).
- Make each shot a sub-composition with the exact duration from `cuts.txt`.
  Follow `/hyperframes-core` for structure and `/hyperframes-animation` for
  motion: translate what you saw into GSAP eases (a sharp start that settles
  becomes `expo.out` or `power4.out`, an overshoot becomes `back.out(1.4)`, and so on).
- Before building a named effect by hand (glitch, grain, shimmer, chart, CRT),
  search `/hyperframes-registry`.
- Put the user's assets in `<project>/assets/`. Their brand colours and type
  replace the reference's.

## 5. Compare and close the gap

    cd <project> && npx -y hyperframes@0.8.155 render -o renders/out.mp4
    scripts/compare-to-reference.sh refs/<name>/<video> <project>/renders/out.mp4 refs/<name>/compare.mp4

Read `compare-sheet.jpg` (reference on the left). For each shot, check that the
cut lands at the same time, the motion has the same feel and speed, the layout
weight matches, and the text is readable at phone size. Fix the biggest gap
first, render again, and compare again. Stop when every shot passes, or when
the remaining gaps are taste calls for the user to make.

## 6. Polish in the Craft apps (optional, on the user's computer)

These are desktop apps installed through ArtCraft Launcher
(https://github.com/storytold/craft-launcher). They can't run in this cloud
container, so hand over clean files:
- **VectorCraft**: logos, icons and shapes. Export SVG into `<project>/assets/` so
  HyperFrames can animate the paths (draw-on, morph).
- **EffectCraft**: compositing and effects passes on the rendered MP4 (glows,
  grain, light leaks) after the HyperFrames render.
- **FilmCraft**: the final cut, colour and sound across several renders.

Tell the user which files to open in which app and what to do there.
