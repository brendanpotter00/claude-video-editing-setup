// A word as a thing in the world: a lit plate with letters on it, w units wide.
import * as THREE from 'three';
import {FONT} from './text';
export const sign = (text: string, w: number, ink: string, c: string, ratio = 3) => {
  const cv = document.createElement('canvas'); cv.width = 1536; cv.height = Math.round(1536 / ratio); const g = cv.getContext('2d')!, H = cv.height;
  g.fillStyle = ink; g.beginPath(); g.roundRect(0, 0, 1536, H, H * 0.3); g.fill(); g.fillStyle = c; g.textAlign = 'center'; g.textBaseline = 'middle';
  let size = H * 0.62; g.font = `850 ${size}px ${FONT}`; size *= Math.min(1, 1340 / g.measureText(text).width); g.font = `850 ${size}px ${FONT}`; g.fillText(text, 768, H * 0.52);
  const map = new THREE.CanvasTexture(cv); map.colorSpace = THREE.SRGBColorSpace; map.anisotropy = 8;
  return new THREE.Mesh(new THREE.PlaneGeometry(w, w / ratio), new THREE.MeshBasicMaterial({map, transparent: true, side: THREE.DoubleSide}));
};
