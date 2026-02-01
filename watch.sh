#!/bin/bash

inotifywait -m -r -e close_write,moved_to "$INPUT_DIR" --format '%w%f' 2>/dev/null | while read file; do
    if [[ "$file" =~ \.(mp3|m4a|flac|wav|ogg|wma|aac)$ ]]; then
        echo "📥 Neue Datei erkannt: $(basename "$file")"
        sleep 2  # Warten bis Datei komplett
        /app/process_single.sh "$file"
    fi
done
