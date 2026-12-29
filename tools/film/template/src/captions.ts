// EDIT only when the automatic split reads badly: chunks(['Drop a ball,', 'and every bounce', ...]) with every word of the film, 2 to 4 words each.
import {chunks} from './lib';
export const CHUNKS = chunks();
