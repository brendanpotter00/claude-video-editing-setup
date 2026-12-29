# A video about a software project

Say to Claude: **"Make a video about the project in ~/code/my-app. The question: why do requests wait in line?"** Without a question Claude proposes three.

## Before you start: where the code goes

- **Claude reads that project.** What it opens is sent to the Claude account you are signed in with, like in any Claude Code session. For a company's code, use an account and a computer your company allows for that.
- The rest stays on your computer: drawing, voice, speech recognition and render run locally.
- Nothing from the project is copied into this repo's git. The film's folder in `projects/` is ignored by git, but it does hold words and code from the project: treat it like the code.

## What Claude does

**1. Agree on the edges.** The folder, the question, who will watch (team, customers, public), and what must not be shown. Read only: change nothing there, run nothing there unless the user says so. Skip secrets: `.env` files, keys, customer data, dumps.

**2. Read.** README and docs, the entry points, then the one path the question is about, from start to end. Look at tests and at the history of the files that matter (`git log --follow`): the why is often there.

**3. Write down what is true.** In the film's `script.md`, under "Claims and sources", one row a claim:

| Claim as said | Source | What it says |
| --- | --- | --- |
| Every request waits for one lock | `server/handle.py:42`, commit abc1234 | `lock.acquire()` before the save |

- A claim about behaviour points at code. **Docs can be out of date:** where docs and code differ, code wins, and the user hears about it.
- A number ("ten times faster") needs a measurement or a link. No source, no number.
- What the code does not say (a reason, a plan) is asked, not guessed.

**4. Check.** A fresh agent gets the claims and the project, not the reasoning, and tries to prove each one wrong. Whatever it breaks is reworded or cut.

**5. One question, one film.** Not a tour of the folders. Follow one thing through the system: one request, one order, one message. Explain a term with what it does, or leave it out.

**6. Pictures.** Start with two looks: [glowing-diagrams](../looks/glowing-diagrams/README.md) for how it works, [evidence](../looks/evidence/README.md) for the real lines of code. Real code is copied from the file with its path and commit; made-up code says EXAMPLE.

**7. Go on** with the stages in [CLAUDE.md](../CLAUDE.md).

## Before you share the film

Watch it once only for this, and let Claude search the script, the labels and the captions for the same things:

- names of colleagues, customers, internal projects, servers and web addresses
- code, file paths, numbers or screenshots that are not public
- anything not released yet
- the post's text and the file's name

The film is yours to share only if your company says so. The made-up narrator should be labelled as AI.
