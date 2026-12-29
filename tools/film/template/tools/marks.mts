// The moments of the film, for snap.sh and the sound.
import {T, EVENTS} from '../src/timing.ts'; import {TOTAL} from '../src/lib.ts'; console.log(process.argv.includes('events') ? JSON.stringify({total: TOTAL, events: EVENTS}) : JSON.stringify(T));
