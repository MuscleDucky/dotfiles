#!/usr/bin/env bash

# Track title scrolling configuration
MAX_LENGTH=30
SCROLL_DELAY=0.3

while true; do
    TITLE=$(mpc -f '%artist% - %title%' current 2>/dev/null)

    if [[ -z "$TITLE" ]]; then
        echo ""
        sleep 2
        continue
    fi

    # Don't scroll short titles
    if (( ${#TITLE} <= MAX_LENGTH )); then
        echo "$TITLE"
        sleep 2
        continue
    fi

    # Add spacing between repetitions
    TEXT="$TITLE     "

    while true; do
        CURRENT=$(mpc -f '%artist% - %title%' current 2>/dev/null)

        # Restart scrolling if track changes
        [[ "$CURRENT" != "$TITLE" ]] && break

        echo "${TEXT:0:MAX_LENGTH}"
        TEXT="${TEXT:1}${TEXT:0:1}"

        sleep "$SCROLL_DELAY"
    done
done
