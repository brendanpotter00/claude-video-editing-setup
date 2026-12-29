import React from 'react';
import {Composition} from 'remotion';
import {Film} from './Film';
import {TOTAL} from './lib';
import SPEED from './speed.json';
export const Root: React.FC = () => <Composition id="Film" component={Film} durationInFrames={TOTAL} fps={30} width={1080} height={1920} defaultProps={{samples: 8, captions: true, speed: SPEED as number}} calculateMetadata={({props}) => ({durationInFrames: Math.round(TOTAL / props.speed)})} />;
