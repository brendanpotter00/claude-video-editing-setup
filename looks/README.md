# Looks

How a film's pictures can look. Two lists, and Claude reads both:

- **This one:** looks with drawing code in this repo. Add yours here: [docs/add-a-look.md](../docs/add-a-look.md).
- **cstack's:** [animated styles](../.claude/skills/animated-video/styles/README.md) (realistic 3D, cel anime, anatomical 3D and more) and [styles round a filmed face](../.claude/skills/video-edit/styles/README.md).

| Look | What it is | Good for | Runs on |
| --- | --- | --- | --- |
| [glowing-diagrams](glowing-diagrams/README.md) | thin glowing lines on black, one colour per meaning | one relation, worked out: queues, trees, curves, data flow | everything |
| [evidence](evidence/README.md) | the real page, code or number on a dark ground, one yellow highlight, one red pen move | proving a claim, showing real code | everything |
| [miniature-3d](miniature-3d/README.md) | a warm toy world of wool, wood and card | a story: one small person against one big thing | Mac (Xcode command line tools) |

Rules that hold for every look: [shared/rules.md](shared/rules.md).

```bash
looks/new-shot.sh LOOK projects/<film>/pictures/<shot>      # copies the look's template; it runs as it is
```

Choosing: draw the **same hard moment** as a still in two looks and compare them. Software and systems usually fit
glowing-diagrams for how it works, with evidence for the real code.
