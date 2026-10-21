#!/usr/bin/env bash
# sync_calendar.sh — Synchronize Google Calendar iCal feed to local cache
set -euo pipefail

URL="${1:-https://calendar.google.com/calendar/ical/axotla01%40alumnos.uaq.mx/public/basic.ics}"
CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}"
CACHE_FILE="$CACHE_DIR/google_calendar.ics"
TMP_FILE="$CACHE_FILE.tmp"

mkdir -p "$CACHE_DIR"

# If user downloaded basic.ics to ~/Downloads, copy it to cache
if [ -f "$HOME/Downloads/basic.ics" ]; then
    cp "$HOME/Downloads/basic.ics" "$CACHE_FILE"
    echo "Calendar loaded from ~/Downloads/basic.ics"
    exit 0
fi

# Download with curl using standard User-Agent header
if curl -s -f -L \
    -A "Mozilla/5.0 (X11; Linux x86_64; rv:130.0) Gecko/20100101 Firefox/130.0" \
    "$URL" -o "$TMP_FILE" 2>/dev/null; then

    if grep -q "BEGIN:VCALENDAR" "$TMP_FILE" 2>/dev/null; then
        mv "$TMP_FILE" "$CACHE_FILE"
        echo "Calendar updated successfully: $CACHE_FILE"
        exit 0
    fi
fi

rm -f "$TMP_FILE"
exit 1
