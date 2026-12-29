// Where words may stand, in pixels of the 1080 x 1920 picture. The numbers and why: .claude/skills/tiktok-safe-area/SKILL.md.
// check.py and tools/areas.sh hold the same numbers.
export const AREA = {left: 70, right: 890, rightLow: 780, lowFrom: 840, top: 290, bottom: 1250};
export const TITLE = {top: 290, bottom: 600}; // while the title is up, nothing else lies here
export const CAPTION = {left: 70, right: 780, top: 1182, bottom: 1250}; // one line, never moves
export const LABEL_BOTTOM = 1170; // labels stay above the caption line
