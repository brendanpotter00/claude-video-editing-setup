# What is in the toy box

`k` is the kit, `s` the scene, `m` a place such as `T(1, 0, 0) * RY(20) * S(0.9)`. Everything stands on y = 0. Sizes at scale 1.
Only what is here is ready; anything else you build from the plain shapes at the bottom.

**Dolls.** `k.worker(m, jumper: hex(0x2f8a86), hat: nil, face: 2, nightcap: false, Pose(...))`, 1.8 tall. Gives back both hands: `h.l`, `h.r`.
- Faces: 0 plain, 1 asleep, 2 smiling, 3 sad, 4 startled. They read down to about 90 px of head.
- Jumpers so far: `cRust` (the main person), teal `0x2f8a86`, mustard `0xd98a2b`, purple `0x7a5aa6`, blue `0x5b74ad`.
- `Pose` is in the doll's own space, **facing -z, its right hand at +x** (turned to face us with `RY(180)`, that hand is on our left). Shoulders at y 1.09, so a hand up is y 1.5, hanging 0.70. Arms reach
  0.65 from the shoulder; a hand asked to go further stops short. Defaults: `hip (0, .62, 0)`, `footL (-.14, 0, 0)`, `footR (.14, 0, 0)`,
  `handL (-.40, .70, -.04)`, `handR (.40, .70, -.04)`, `lean`, `twist`, `headPitch` (+ looks down), `headYaw` (+ to its left), `headRoll`, `elbL`, `elbR` (where elbows point).
- Sitting: hip y 0.58, feet at z -0.35, with `stool` or `k.chair`.
- `gradCap(k, k.head)` right after the worker puts a graduation cap on it, on top of the wool hat; that is how it is meant to look. `pt(k.head, V3(0, 0, 0))` is the middle of its head.

**The machine (always white with cyan).**
- `k.machine(m, wrist:, aim:, grip: 0.5, lamp: 0.5, lampFog: 0, up1: 1.05, up2: 1.05)`: arm on tracks. `wrist` and `aim` are points in the scene; the grip hangs
  0.5 below the wrist. The arm reaches `up1 + up2` from a shoulder 0.98 up. The base is 1.2 wide, 1.5 deep and 0.87 high; `m` with `RY(90)` shows its side.
  A label fits on its white front: `s.text("AI", size: 0.2, depth: 0.03, m * T(0, 0.36, 0.59), k.ink)`.
- `vending(k, m, screen: ["line one", "line two"], size: 0.215, name: "AI")`: big box, 2.7 wide, 3.9 high, faces the camera. About 15 letters a line.
- `pushButton(k, m)`: red button, top at 1.14.

**Things made and things said.**
- `easel(k, m)` with a sailing boat on it (`stage: 1` leaves the boat out), 2 high, faces the camera. `brush(k, from, to, tip: colour)`, `palette(k, m)`, `mallet(k, m)`.
- `sheet(k, m, w: 0.9, h: 1.1, ["Grade", "A+"], size: 0.26)`: card with words. `book(k, m, color: hex(0xc9542e), words: "YEAR 1")`: 1.2 wide, 0.24 thick, stack by adding 0.24.
  The colour is a plain `hex(...)`, not an `s.mat(...)`.
- `bubble(k, m, 0.8, tail: 1, lines: nil, words: "no way!", size: 0.33)`: red felt comment, 1.5 wide at 1. Red means anger or danger, so only for that.
- `picture(k, m)`: the same cat picture every time. `Junk(k)` once, then `.card(m, i)`: small bad videos, each `i` different.
- `k.sign(m, ["OTHER", "SIDE: ?"], w: 2, h: 1, size: 0.3)`, `k.desk(m, on: true)`, `k.chair(m)`, `k.mug(m)`, `stool(k, m)`, `k.stones(m)` (four numbered slabs),
  `k.lantern(m)` (hangs from its ring), `k.lighthouse(m, height: 14)`, `k.plank(m, mine: true, seed: 1)`, `k.bridge(z0: 2, z1: -8)`, `k.cliff(m, seed: 1)`.
- `heap(n: 26, r: 1.15, h: 0.45) { m, i in picture(k, m) }`: a low heap of anything flat; it lays things on their backs.

**Places.** `room(k, wall: colour)`: wooden floor, painted wall at z -2.7. `stage(k)` with `onStage(s)`: hanging floor 4.6 wide for the layout with the face.
Nothing at all: a plain peach sky, good for one big thing.

**Plain shapes.** `s.box(w, h, l, m, colour, r: 0.03)`, `s.ball(r, m, colour)`, `s.cyl(r, h, m, colour)`, `s.tube(a, b, r, colour)`, `s.torus(R, r, m, colour)`,
`s.text("words", size: 0.3, depth: 0.03, m, colour)`, `disc(s, r, m, colour)` and `plate(s, [SIMD2(x, y), ...], m, colour)` (flat, facing the camera).
`plate` only does outlines without dents (a star is two or more plates); `h:` is its thickness.

**Colours.** Ready: `k.wood`, `k.woodD`, `k.amber`, `k.white`, `k.cream`, `k.paper`, `k.ink`, `k.rust`, `k.redM`, `k.brass`, `k.steel`, `k.slate`, `k.grass`, `k.joint` (dark),
`k.cyanE` and `k.amberE` (glowing). New: `s.mat(hex(0x2f8a86), rough: 0.8, tex: .felt)`, with `tex` one of `.wood .knit .card .felt .brick .brushed`.

**Camera and light.** `cam(s, from, to, 40, focus: point)`: 40 is how wide, 30 to 46 used. `s.shift = 0.16` slides the picture up 154 px without tilting.
`world(1)` gives warm late light from the left; `s.sunCol`, `s.skyGain` and `s.light(point, colour * 14, radius: 0.8, fog: 0)` change it.
