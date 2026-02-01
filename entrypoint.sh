#!/bin/bash
set -e

echo "🎵 Musik Library Manager v1.0"
echo "═══════════════════════════════════════"

# Beets Config erstellen
mkdir -p ~/.config/beets /config
cat > ~/.config/beets/config.yaml << CONF
directory: $LIBRARY_DIR
library: /config/library.db

import:
  write: yes
  move: yes
  copy: no
  autotag: yes
  quiet: yes
  quiet_fallback: skip
  duplicate_action: skip

paths:
  default: \$albumartist/\$album%aunique{}/\$track - \$title
  singleton: \$artist/\$title
  comp: Compilations/\$album%aunique{}/\$track - \$title

plugins: chroma fetchart embedart$([ -n "$LASTFM_API_KEY" ] && echo " lastgenre")

chroma:
  auto: yes

acoustid:
  apikey: ${ACOUSTID_API_KEY}

fetchart:
  auto: yes
  sources: coverart itunes amazon

embedart:
  auto: yes

$([ -n "$LASTFM_API_KEY" ] && echo "lastgenre:
  auto: yes
  api_key: ${LASTFM_API_KEY}")

match:
  strong_rec_thresh: 0.04
CONF

mkdir -p "$LIBRARY_DIR" "$INPUT_DIR"

echo ""
echo "📋 Konfiguration:"
echo "   Input:     $INPUT_DIR"
echo "   Library:   $LIBRARY_DIR"
echo "   API Port:  5000"
echo ""
echo "   Watch Mode:     $WATCH_MODE"
echo "   Scan Interval:  ${SCAN_INTERVAL}s"
echo "   Parallel Jobs:  $PARALLEL_JOBS"
echo ""

# Starte API Server im Hintergrund
python3 /app/server.py &

if [ "$WATCH_MODE" = "true" ]; then
    echo "👁️ Watch Mode aktiv - überwache $INPUT_DIR"
    /app/watch.sh &
fi

# Initiales Scannen
echo ""
echo "🔍 Führe initialen Scan durch..."
/app/process.sh

# Periodisches Scannen
while true; do
    sleep "$SCAN_INTERVAL"
    echo ""
    echo "🔄 Periodischer Scan (alle ${SCAN_INTERVAL}s)..."
    /app/process.sh
done
