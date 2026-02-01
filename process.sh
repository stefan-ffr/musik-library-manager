#!/bin/bash

TRASH_DIR="$INPUT_DIR/.trash"
mkdir -p "$TRASH_DIR"

# Konvertierung
convert_file() {
    local file="$1"
    local newfile="${file%.*}.mp3"
    
    if ffmpeg -i "$file" -acodec libmp3lame -ab "$AUDIO_BITRATE" -threads "$FFMPEG_THREADS" -y "$newfile" -loglevel error 2>/dev/null; then
        rm "$file" 2>/dev/null
        echo "✅ $(basename "$file")"
    else
        [ "$DELETE_CORRUPTED" = "true" ] && rm "$file" 2>/dev/null
        echo "❌ $(basename "$file")"
    fi
}
export -f convert_file
export AUDIO_BITRATE FFMPEG_THREADS DELETE_CORRUPTED

# Phase 1: Konvertieren
FORMAT_PATTERN=$(echo "$CONVERT_FORMATS" | sed 's/,/\\|/g')
find "$INPUT_DIR" -type f -regextype posix-extended \
    -iregex ".*\.(${FORMAT_PATTERN})" \
    ! -path "$LIBRARY_DIR/*" ! -path "$TRASH_DIR/*" -print0 2>/dev/null | \
    xargs -0 -P "$PARALLEL_JOBS" -I {} bash -c 'convert_file "$@"' _ {} 2>/dev/null

# Phase 2: Import
IMPORTED=0
find "$INPUT_DIR" -name "*.mp3" -type f ! -path "$LIBRARY_DIR/*" ! -path "$TRASH_DIR/*" 2>/dev/null | while read file; do
    result=$(beet import -sq "$file" 2>&1)
    
    if echo "$result" | grep -qE "Skipping|already in the library|No files"; then
        [ "$DELETE_SKIPPED" = "true" ] && mv "$file" "$TRASH_DIR/" 2>/dev/null
    else
        ((IMPORTED++))
        # Media Server benachrichtigen
        /app/notify_servers.sh 2>/dev/null &
    fi
done

# Statistik
echo "📊 Library: $(beet stats 2>/dev/null | grep Tracks | awk '{print $2}') Tracks"
