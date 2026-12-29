// EDIT: the camera. Calm: a move takes 0.7 s or longer, a rest 1.5 s or longer, no shot under 1.5 s, all at the final speed. ./calm.sh measures it.
import {camera} from './kit/shots.ts';
import {T} from './timing.ts';
export const CAM = camera(T.end);
CAM.shot('bounce', 0, [{at: 0, p: [0, 0], w: 3.7, px: 400, py: 1090, pitch: 7}, {at: T.l2, p: [0, 0], w: 3.6, px: 400, py: 1090, pitch: 7}]);
CAM.shot('squash', T.l2, [{at: T.l2, p: [0, 0], w: 1.55, px: 440, py: 1060, pitch: 5}, {at: T.l3, p: [0, 0], w: 1.45, px: 440, py: 1060, pitch: 5}]);
CAM.loop('follow', T.l3, [{at: T.l3, p: [0, 0], w: 2.7, px: 440, py: 1080, pitch: 7}, {at: T.end - 42, p: [0, 0], w: 2.6, px: 440, py: 1080, pitch: 7}]); // the last key, the first frame's picture, comes by itself
