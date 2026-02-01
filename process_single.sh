#!/bin/bash
file="$1"

if [[ "$file" =~ \.(m4a|flac|wav|ogg|wma|aac)$ ]]; then
    newfile="${file%.*}.mp3"
    if ffmpeg -i "$file" -acodec libmp3lame -ab "$AUDIO_BITRATE" -y "$newfile" -loglevel error 2>/dev/null; then
        rm "$file"
        file="$newfile"
    fi
fi

if [[ "$file" =~ \.mp3$ ]]; then
    result=$(beet import -sq "$file" 2>&1)
    if echo "$result" | grep -qE "Skipping|already"; then
        [ "$DELETE_SKIPPED" = "true" ] && rm "$file" 2>/dev/null
    else
        /app/notify_servers.sh 2>/dev/null &
    fi
fi
