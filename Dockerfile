FROM python:3.12-slim

LABEL maintainer="Stefan"
LABEL description="Musik Library Manager - Hält deine Bibliothek für Jellyfin/Plex/Navidrome/Kodi aktuell"
LABEL version="1.0"

# System-Abhängigkeiten
RUN apt-get update && apt-get install -y --no-install-recommends \
    ffmpeg \
    libchromaprint-tools \
    inotify-tools \
    curl \
    cron \
    && rm -rf /var/lib/apt/lists/*

# Python-Pakete
RUN pip install --no-cache-dir \
    beets \
    pyacoustid \
    requests \
    pylast \
    flask \
    watchdog

WORKDIR /app
COPY *.py /app/
COPY *.sh /app/
RUN chmod +x /app/*.sh

# Volumes
VOLUME ["/musik-input", "/musik-library", "/config"]

# Ports
EXPOSE 5000

# Environment
ENV ACOUSTID_API_KEY=""
ENV LASTFM_API_KEY=""

# Parallelisierung
ENV PARALLEL_JOBS="8"
ENV FFMPEG_THREADS="2"

# Audio
ENV AUDIO_BITRATE="320k"
ENV CONVERT_FORMATS="m4a,flac,wav,ogg,wma,aac"

# Verhalten
ENV DELETE_SKIPPED="true"
ENV DELETE_CORRUPTED="true"
ENV WATCH_MODE="true"
ENV SCAN_INTERVAL="300"

# Media Server Integration
ENV JELLYFIN_URL=""
ENV JELLYFIN_API_KEY=""
ENV PLEX_URL=""
ENV PLEX_TOKEN=""
ENV NAVIDROME_URL=""
ENV SUBSONIC_USER=""
ENV SUBSONIC_PASS=""

# Pfade
ENV INPUT_DIR="/musik-input"
ENV LIBRARY_DIR="/musik-library"

ENTRYPOINT ["/app/entrypoint.sh"]
