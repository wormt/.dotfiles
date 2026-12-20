#!/bin/sh
# reads stdin
voice="${KOKORO_VOICE:-am_puck}"
text="$(cat)"
[ -n "$text" ] || exit 0
jq -n --arg t "$text" --arg v "$voice" \
    '{model: "kokoro", input: $t, voice: $v, response_format: "wav", stream: true}' |
    curl -sf -X POST -H 'Content-Type: application/json' -d @- \
        http://cherubim.ts.brainworm.homes:8880/v1/audio/speech |
    paplay
