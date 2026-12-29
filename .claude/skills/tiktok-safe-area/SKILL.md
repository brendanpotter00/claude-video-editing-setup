---
name: tiktok-safe-area
description: Which part of a vertical video TikTok, Reels and Shorts cover with their buttons and text, and how to check a video or picture against it. Use when placing or checking titles, labels, captions, drawings or a cover in a 1080x1920 video.
---

# The area the apps cover

![The frame: green is free, red is covered](area.png)

All numbers are pixels of a 1080 x 1920 frame. This is the one place they are written down.

| What | Where |
| --- | --- |
| **Free:** words, labels, captions, drawings, the thing the scene is about | x 70 to 890, y 290 to 1250, and left of x 780 below y 840 |
| Title | x 70 to 890, y 290 to 600 |
| Caption line, one place for the whole video | x 70 to 780, y 1182 to 1250 |
| Cover: what a profile grid shows of it | x 60 to 1020, y 420 to 1500 |

- **The world runs to every edge.** Ground, walls and sky fill the red part too; only nothing the viewer needs stands there.
- **A filmed face may fill the covered part.** The area is for the visuals and the words.
- **A title that must survive the profile grid** starts at y 430 or lower. Otherwise pick a later frame as the cover when posting.
- **The post's own text is one line.** With two or three the free part ends at about y 1000.
- **These are careful guesses:** no app publishes numbers for normal posts. They come from ad templates and creator guides. Post one test video to be sure.

## Check it

| What you have | Command, from the repo root |
| --- | --- |
| A film | `tools/film/check.py VIDEO`: reads title, labels and captions off the frames |
| One still | `node looks/shared/shoot.mjs f.jpg`, then look at `f-check.jpg`: covered parts in red |

A script finds words, not drawings, and only at the moments it looks. So look yourself at one frame a second, and wherever the camera moves: a label that rests inside can slide out. Check labels on stills before the full-size render.

## When a number changes

Change it here and in `area.svg` (`area.png` is a screenshot of it), then in the code that has it typed in: `grep -rnE "1250|1182" looks tools/film`.
