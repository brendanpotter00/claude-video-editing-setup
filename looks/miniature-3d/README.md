# 3D miniature

**Suits:** stories and warmth: one small person against one big thing.
**Built with:** a small renderer in Swift and Metal, in `template/`. Mac only. It needs Xcode's command line tools (`xcode-select --install`), not Blender.
**Its bar:** everything could be made by hand, late sun from the left, one huge object, feeling shown with the whole body.
**Typical failure:** charming and proves nothing; hands that miss what they hold.
**Only stills.** For movement, render a still a state and move between them in Remotion, or draw a sequence by changing `Scene.swift` step by step.

Read [the rules for every look](../shared/rules.md) first.

## What makes it this

1. **Everything could be made by hand:** ribbed wool, painted wood, felt, card, brass. Soft round edges, nothing glossy.
2. **Dolls 1.8 high, a third of it head and hat.** The same doll is always the main person.
3. **Colours mean something.** Warm wood and wool: people and what they make. White with cyan lights: the machine. Red: trouble, or the button.
4. **Late sun from the left,** soft shadows, a plain painted wall. The far things go slightly out of focus.
5. **Small people, big things.** One huge object and one to three dolls beside it.
6. **Few words, and only on objects:** a screen, a sign, a book's spine.

## From a line to a picture

1. **What real thing proves this line?** Build the picture round it: the true number as things you can count, the true page on a sign (`s.image`).
2. **Who wants what, and what is in the way?** That is the doll, the thing they reach for, and the big object.
3. **Turn the idea into a job or a machine you could build on a table.**
4. **Show feeling with the whole body:** slumped, arms up, back turned. The face is too small to carry it.
5. **Let one thing be too big, too many or too tidy.** That is where the joke is.

## Make one

1. `looks/new-shot.sh miniature-3d FOLDER`. **You only write `Scene.swift`.** [props.md](props.md) lists every doll, prop, colour and light, with sizes.
2. In the folder: `swiftc -O *.swift -o mini && ./mini full --draft`. About 10 s to build, 1 s a picture. It prints where each `s.mark(...)` lands on the frame: mark what the point depends on **and both ends of every word**, and move them until nothing says OUTSIDE.
3. Look at the draft, fix one thing at a time. In this order: camera, big object, dolls, hands, light.
4. **Hands:** place the thing first, then ask for the hand there. `Pose` is in the doll's own space, so after turning the doll, check again.
5. **Feet at y = 0, or on something.** Seats and floors have their height in `props.md`.
6. Final: `./mini full` (20 to 70 s), then `node looks/shared/shoot.mjs FOLDER/full.html FOLDER/out.jpg`.
   With a filmed person: the `face` shot and `face.html`, which wants a film still in `pic/face.jpg` and the person cut out in `pic/face-cut.png`.

## Check before showing

Does every hand touch what it holds, every foot the floor? Does anything cut through something else? Does the main doll's body show the feeling with the face covered?
