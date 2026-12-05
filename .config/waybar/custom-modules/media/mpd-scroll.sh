#!/usr/bin/env bash

MAX_LENGTH=30
SCROLL_DELAY=0.3

while true; do
    STATUS=$(mpc status 2>/dev/null | grep -oE '\[playing\]|\[paused\]' | head -1)
    TITLE=$(mpc -f '%artist% - %title%' current 2>/dev/null)

    if ! mpc status >/dev/null 2>&1; then
        echo '{"text":"MPD disconnected","class":"disconnected"}'
        sleep 2
        continue
    fi

    if [[ -z "$TITLE" ]]; then
        echo '{"text":"MPD stopped","class":"stopped"}'
        sleep 2
        continue
    fi

    if [[ "$STATUS" == "[paused]" ]]; then
        CLASS="paused"
    else
        CLASS="playing"
    fi

    TEXT="$TITLE     "

    while true; do
        CURRENT=$(mpc -f '%artist% - %title%' current 2>/dev/null)
        NEW_STATUS=$(mpc status 2>/dev/null | grep -oE '\[playing\]|\[paused\]' | head -1)

        [[ "$CURRENT" != "$TITLE" || "$NEW_STATUS" != "$STATUS" ]] && break

        if (( ${#TITLE} <= MAX_LENGTH )); then
            DISPLAY="$TITLE"
        else
            DISPLAY="${TEXT:0:MAX_LENGTH}"
            TEXT="${TEXT:1}${TEXT:0:1}"
        fi

        printf '{"text":"%s","class":"%s"}\n' \
            "$(echo "$DISPLAY" | sed 's/\\/\\\\/g; s/"/\\"/g')" "$CLASS"

        sleep "$SCROLL_DELAY"
    done
done
