#!/bin/bash

# Jellyfin
if [ -n "$JELLYFIN_URL" ] && [ -n "$JELLYFIN_API_KEY" ]; then
    curl -s -X POST "$JELLYFIN_URL/Library/Refresh" \
        -H "X-Emby-Token: $JELLYFIN_API_KEY" >/dev/null 2>&1
    echo "📺 Jellyfin Library Refresh getriggert"
fi

# Plex
if [ -n "$PLEX_URL" ] && [ -n "$PLEX_TOKEN" ]; then
    curl -s -X GET "$PLEX_URL/library/sections/all/refresh?X-Plex-Token=$PLEX_TOKEN" >/dev/null 2>&1
    echo "📺 Plex Library Refresh getriggert"
fi

# Navidrome/Subsonic
if [ -n "$NAVIDROME_URL" ] && [ -n "$SUBSONIC_USER" ]; then
    SALT=$(openssl rand -hex 8)
    TOKEN=$(echo -n "${SUBSONIC_PASS}${SALT}" | md5sum | cut -d' ' -f1)
    curl -s "$NAVIDROME_URL/rest/startScan?u=$SUBSONIC_USER&t=$TOKEN&s=$SALT&v=1.16.1&c=musik-manager" >/dev/null 2>&1
    echo "📺 Navidrome Scan getriggert"
fi
