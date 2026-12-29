// The camera of the whole film, shot by shot. Three faults of earlier films cannot happen here:
//  - a blur sample never leaves the shot its frame belongs to (the first frame after a cut mixed two pictures);
//  - nothing is ever asked for a moment before frame 0 or after the end (lookups came back empty);
//  - the last shot made with loop() ends exactly where the first one starts (the loop jumped).
import * as THREE from 'three';
import {aim, rig, type CamKey, type CamPose} from './motion/camera.ts';
import {ramp, type Ease} from './motion/time.ts';
const MM = 50, K = 0.8889 / (18 / MM), D = Math.PI / 180, still: Ease = (x) => x;
export const soft = ramp({inP: 2, outP: 2});
// A camera by what it shows: at frame `at` the point p stands at pixel (px, py) and the picture is w units wide there.
// yaw and pitch in degrees. `move: true` = a real move into this key; without it the camera only drifts.
export type Key = {at: number; p: [number, number, number?]; w: number; px?: number; py?: number; yaw?: number; pitch?: number; move?: boolean};
const view = ({at, p, w, px = 425, py = 770, yaw = 0, pitch = 0, move}: Key): CamKey => {
  const a = yaw * D, b = pitch * D, dir = new THREE.Vector3(Math.sin(a) * Math.cos(b), Math.sin(b), Math.cos(a) * Math.cos(b));
  const right = new THREE.Vector3(Math.cos(a), 0, -Math.sin(a)), up = dir.clone().cross(right);
  const look = new THREE.Vector3(p[0], p[1], p[2] ?? 0).addScaledVector(right, ((540 - px) / 1080) * w).addScaledVector(up, ((py - 960) / 1080) * w);
  return {at, look, pos: look.clone().addScaledVector(dir, w * K), mm: MM, ease: move ? soft : still};
};
export type Shot = {name: string; from: number; keys: Key[]; rig: (t: number) => CamPose};
export const camera = (end: number) => {
  const S: Shot[] = []; let home: Key | null = null;
  const shot = (name: string, from: number, keys: Key[]) => {
    if (S.length && from <= S[S.length - 1].from) throw new Error(`shot "${name}" starts before the one in front of it`);
    if (!S.length && from !== 0) throw new Error('the first shot starts at frame 0');
    home ??= keys[0]; S.push({name, from, keys, rig: rig(keys.map(view))});
  };
  // The last shot. It moves back to the first frame's picture and arrives there on the film's last frame.
  const loop = (name: string, from: number, keys: Key[]) => shot(name, from, [...keys, {...home!, at: end, move: true}]);
  // a cut lies half a frame early, so a frame that falls exactly on it belongs to the new shot
  const shotAt = (fr: number) => { let i = 0; while (i < S.length - 1 && fr >= S[i + 1].from - 0.5) i++; return i; };
  const inShot = (fr: number, t: number) => { const i = shotAt(fr); return Math.min(end, Math.max(0, S[i].from - 0.5, i < S.length - 1 ? Math.min(t, S[i + 1].from - 0.501) : t)); };
  const rigAt = (fr: number) => S[shotAt(fr)].rig(fr);
  const setCamera = (cam: THREE.PerspectiveCamera, t: number) => { aim(cam, rigAt(t)); cam.near = 0.1; cam.far = 700; cam.updateProjectionMatrix(); };
  const eye = new THREE.PerspectiveCamera(40, 1080 / 1920, 0.1, 700);
  // where a point of the world stands in the picture, in pixels
  const pixel = (fr: number, p: [number, number, number]) => { eye.aspect = 1080 / 1920; setCamera(eye, inShot(fr, fr)); const v = new THREE.Vector3(...p).project(eye); return [540 + v.x * 540, 960 - v.y * 960] as [number, number]; };
  return {SHOTS: S, shot, loop, shotAt, inShot, rigAt, setCamera, pixel};
};
export type Camera = ReturnType<typeof camera>;
