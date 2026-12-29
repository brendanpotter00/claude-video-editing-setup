#!/bin/bash
# Camera moves, rests and label times against the calm rule, in seconds of the finished film. Takes a second, renders nothing.
exec "$(dirname "$0")/tools/run.sh" tools/calm.mts
