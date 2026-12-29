# Sound effects

32 effects with a [catalog](catalog.json) listing tags, duration, suggested use, source and
licence. All are FLAC cut from Freesound previews (`source_in`/`source_out` are seconds in that
preview). `peak_dbfs` is the sample peak and `rms_dbfs` the whole-clip RMS, both measured with
FFmpeg `astats`.

## Rights

Every effect here is a CC0 1.0 recording from Freesound (`license`, `source_url`); crediting the
uploader is courteous, not required. Each page was opened on 2026-12-29 and still said CC0.

cstack holds 29 more. This repo leaves them out: 28 without a proven licence, and one whose page
at Freesound is gone. So the numbers start at `sfx-29`. `scripts/filter-cstack.py` does this on
every update, and puts this file in place of cstack's.

## Known limits

Clips were checked by label, waveform, measurement and decode, not by listening
(`review_status`). Several are stand-ins for what their title names (the foghorn is a PVC pipe,
the servo a pitched DC motor, the switch clack a breaker); `impact-deep` and `whoosh-deep` sit
mostly below 120 Hz, so layer them for phone speakers. `sfx-56` to `sfx-61` are 23 to 31 s
ambience beds (tag `loop`) measured for steadiness (1 s level within 4 dB); their ends are faded,
not looped seamlessly, so crossfade when extending them.
