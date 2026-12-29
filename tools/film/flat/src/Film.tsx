// The order of the layers. Nothing here is about one film: the drawing is set.tsx, the camera shots.ts, the words labels.ts, title.ts and captions.ts.
import React from 'react';
import {AbsoluteFill, useCurrentFrame} from 'remotion';
import {Flat} from './kit/flat';
import {Captions} from './kit/captions';
import {Labels} from './kit/labels';
import {Title, titleUp} from './kit/title';
import {Scene, GROUND} from './set';
import {CAM} from './shots';
import {T} from './timing';
import {LABELS} from './labels';
import {CHUNKS} from './captions';
import {ROWS, INK, LETTERS} from './title';
const CUTS = CAM.SHOTS.slice(1).map((s) => s.from);
// speed: 1 = as recorded, 1.25 = a quarter faster. fr is film time in frames; everything on screen hangs on it, so this is the only place that knows the speed.
// samples (blur) means nothing here: lines need none.
export type FilmProps = {samples: number; captions: boolean; speed: number};
export const Film: React.FC<FilmProps> = ({captions, speed}) => {
  const fr = useCurrentFrame() * speed;
  return (
    <AbsoluteFill style={{background: GROUND}}>
      <Flat fr={fr} cam={CAM}><Scene t={fr} shot={CAM.SHOTS[CAM.shotAt(fr)].name} /></Flat>
      <Labels list={LABELS} fr={fr} cam={CAM} end={T.end} titleUp={titleUp(fr, speed, T.end)} />
      <Title rows={ROWS} ink={INK} c={LETTERS} fr={fr} speed={speed} end={T.end} />
      {captions && <Captions fr={fr} chunks={CHUNKS} cuts={CUTS} />}
    </AbsoluteFill>
  );
};
