// EDIT: the world and how it stands at any moment. pose(t, shot) places everything for film time t (a float) as a pure function
// of t: no clock, no Math.random (use rand from kit/motion/time.ts), because the shutter asks for many moments a frame.
// At T.end everything must stand as it does at 0, or the loop jumps.
import * as THREE from 'three';
import {T, HITS, GO, FALL, KEEP} from './timing';
import {clamp01, easeInOut, lerp} from './kit/motion/time.ts';
import {sign} from './kit/sign';
export const SKY = '#0a1430', EXPOSURE = 1.15, BLOOM = {strength: 0.28, radius: 0.5, threshold: 1.0};
const R = 0.26, HIGH = 1.2, X = [-0.75, 0.85], sm = (t: number, a: number, b: number) => easeInOut(clamp01((t - a) / (b - a)));
// height of the ball's lowest point, and which bounce it is in
const fall = (t: number) => {
  if (t < GO) return HIGH; if (t < HITS[0]) return HIGH * (1 - ((t - GO) / FALL) ** 2);
  for (let i = 0; i < HITS.length - 1; i++) if (t < HITS[i + 1]) { const u = (t - HITS[i]) / (HITS[i + 1] - HITS[i]); return HIGH * KEEP ** (2 * i + 2) * 4 * u * (1 - u); }
  return 0;
};
const stripes = () => { const c = document.createElement('canvas'); c.width = 512; c.height = 256; const g = c.getContext('2d')!; g.fillStyle = '#ff6a3d'; g.fillRect(0, 0, 512, 256); g.fillStyle = '#fff3e6'; g.fillRect(0, 108, 512, 40); g.fillRect(0, 0, 512, 22); g.fillRect(0, 234, 512, 22); const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; return t; };
export const build = (scene: THREE.Scene) => {
  scene.fog = new THREE.FogExp2(SKY, 0.05);
  const root = new THREE.Group(), add = <O extends THREE.Object3D>(o: O) => { root.add(o); return o; };
  const floor = add(new THREE.Mesh(new THREE.PlaneGeometry(60, 60), new THREE.MeshStandardMaterial({color: '#31508f', roughness: 0.55, metalness: 0.1}))); floor.rotation.x = -Math.PI / 2; floor.receiveShadow = true;
  const ball = add(new THREE.Mesh(new THREE.SphereGeometry(R, 64, 48), new THREE.MeshPhysicalMaterial({map: stripes(), roughness: 0.35, clearcoat: 0.6, clearcoatRoughness: 0.25}))); ball.castShadow = true;
  // a mark where every bounce ends, so the eye sees them get lower
  const marks = [0, 1, 2, 3].map((i) => { const m = add(new THREE.Mesh(new THREE.TorusGeometry(R * 1.06, 0.012, 12, 64), new THREE.MeshBasicMaterial({color: '#9fc3ff', transparent: true}))); m.userData.i = i; return m; });
  const glow = add(new THREE.Mesh(new THREE.CircleGeometry(1, 64), new THREE.ShaderMaterial({transparent: true, depthWrite: false, uniforms: {k: {value: 0}}, vertexShader: 'varying vec2 p; void main() { p = position.xy; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.); }', fragmentShader: 'varying vec2 p; uniform float k; void main() { float d = exp(-dot(p, p) * 7.); gl_FragColor = vec4(vec3(2.6, 0.95, 0.16) * k, d * k); }'}))); glow.rotation.x = -Math.PI / 2; glow.position.y = 0.004; glow.scale.setScalar(0.75);
  const board = add(sign('Follow', 1.15, '#ffb347', '#2a1503')); board.position.set(0.28, 0.8, -0.35);
  const key = add(new THREE.DirectionalLight('#fff1dc', 3.4)); key.position.set(-3, 6, 4); key.castShadow = true; key.shadow.mapSize.set(2048, 2048); key.shadow.radius = 6; Object.assign(key.shadow.camera, {left: -4, right: 4, top: 4, bottom: -4, near: 1, far: 16});
  const rim = add(new THREE.DirectionalLight('#6aa8ff', 2.4)); rim.position.set(4, 2.5, -5); add(new THREE.HemisphereLight('#7fa6ff', '#1b2a55', 1.1));
  const xAt = (t: number) => lerp(X[0], X[1], clamp01((t - GO) / (T.l2 - GO)));
  const pose = (t: number, shot: string) => {
    let x = 0, y = 0, flat = 0, turn = 0;
    if (shot === 'bounce') { x = xAt(t); y = fall(t); turn = -(x - X[0]) * 2.4; flat = HITS.reduce((s, h, i) => s + 0.2 * KEEP ** i * Math.exp(-(((t - h) / 2) ** 2)), 0); }
    if (shot === 'squash') { const down = clamp01((t - T.lands2 + 4) / (T.squash2 - T.lands2 + 4)), up = sm(t, T.heat2 + 6, T.heat2 + 30); y = 0.62 * (1 - down * down) + 0.16 * up; flat = 0.36 * sm(t, T.squash2, T.squash2 + 9) * (1 - up); }
    if (shot === 'follow') { const back = sm(t, T.end - 42, T.end - 4); x = X[0] * back - 0.42 * (1 - back); y = HIGH * back; }
    const sy = 1 - flat, sx = 1 / Math.sqrt(sy); ball.position.set(x, y + R * sy, 0); ball.scale.set(sx, sy, sx); ball.rotation.set(0.35, 0, turn);
    for (const m of marks) { const i = m.userData.i as number, h = i ? HIGH * KEEP ** (2 * i) : HIGH, when = i ? (HITS[i - 1] + HITS[i]) / 2 : GO; m.position.set(xAt(when), h + R, -0.02); (m.material as THREE.MeshBasicMaterial).opacity = shot === 'bounce' ? 0.9 * sm(t, when, when + 8) : 0; m.visible = shot === 'bounce'; }
    glow.visible = shot === 'squash'; (glow.material as THREE.ShaderMaterial).uniforms.k.value = sm(t, T.energy2, T.heat2 + 6);
    board.visible = shot === 'follow'; const up = sm(t, T.l3, T.l3 + 16) * (1 - sm(t, T.end - 40, T.end - 18)); board.scale.setScalar(Math.max(0.001, up)); (board.material as THREE.MeshBasicMaterial).opacity = up;
  };
  return {root, pose};
};
