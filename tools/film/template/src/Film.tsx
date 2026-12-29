// The order of the layers. Nothing here is about one film: the world is set.ts, the camera shots.ts, the words labels.ts, title.ts and captions.ts.
import React, {useMemo} from 'react';
import {AbsoluteFill, useCurrentFrame} from 'remotion';
import {useThree} from '@react-three/fiber';
import * as THREE from 'three';
import {ThreeCanvas} from './kit/three-canvas';
import {Finish} from './kit/finish';
import {Shutter} from './kit/motion/shutter';
import {Captions} from './kit/captions';
import {Labels} from './kit/labels';
import {Title, titleUp} from './kit/title';
import {build, SKY, EXPOSURE, BLOOM} from './set';
import {CAM} from './shots';
import {T} from './timing';
import {LABELS} from './labels';
import {CHUNKS} from './captions';
import {ROWS, INK, LETTERS} from './title';
const CUTS = CAM.SHOTS.slice(1).map((s) => s.from);
const World: React.FC<{samples: number; speed: number}> = ({samples, speed}) => {
  const fr = useCurrentFrame() * speed, gl = useThree((s) => s.gl), scene = useThree((s) => s.scene), camera = useThree((s) => s.camera) as THREE.PerspectiveCamera;
  const st = useMemo(() => { gl.shadowMap.enabled = true; gl.shadowMap.type = THREE.PCFShadowMap; scene.background = new THREE.Color(SKY); return build(scene); }, [gl, scene]);
  const pose = (t: number) => { const q = CAM.inShot(fr, t); st.pose(q, CAM.SHOTS[CAM.shotAt(fr)].name); CAM.setCamera(camera, q); };
  return <><primitive object={st.root} /><Shutter fr={fr} pose={pose} samples={samples} shutter={0.35 * speed} bloom={BLOOM} /></>;
};
// speed: 1 = as recorded, 1.25 = a quarter faster. fr is film time in frames; everything on screen hangs on it, so this is the only place that knows the speed.
export type FilmProps = {samples: number; captions: boolean; speed: number};
export const Film: React.FC<FilmProps> = ({samples, captions, speed}) => {
  const fr = useCurrentFrame() * speed;
  return (
    <AbsoluteFill style={{background: SKY}}>
      <Finish fr={fr} bloom={0}><ThreeCanvas width={1080} height={1920} dpr={1} gl={{antialias: false}} onCreated={({gl}) => { gl.toneMapping = THREE.ACESFilmicToneMapping; gl.toneMappingExposure = EXPOSURE; }}><World samples={samples} speed={speed} /></ThreeCanvas></Finish>
      <Labels list={LABELS} fr={fr} cam={CAM} end={T.end} titleUp={titleUp(fr, speed, T.end)} />
      <Title rows={ROWS} ink={INK} c={LETTERS} fr={fr} speed={speed} end={T.end} />
      {captions && <Captions fr={fr} chunks={CHUNKS} cuts={CUTS} />}
    </AbsoluteFill>
  );
};
