# 🎵 Musik Library Manager

Hält deine Musikbibliothek automatisch aktuell für Jellyfin, Plex, Navidrome & Kodi.

## Features

- 🔍 Automatische Fingerprint-Erkennung
- 📁 Saubere Ordnerstruktur (Artist/Album/Track.mp3)
- 👁️ Watch Mode - erkennt neue Dateien sofort
- 🔄 Periodisches Scannen
- 📺 Media Server Integration (Jellyfin, Plex, Navidrome)
- 🌐 REST API für Status & Steuerung

## Schnellstart

```bash
docker-compose up -d
```

## API Endpoints

| Endpoint | Methode | Beschreibung |
|----------|---------|--------------|
| `/health` | GET | Health Check |
| `/stats` | GET | Library Statistik |
| `/scan` | POST | Manueller Scan |
| `/artists` | GET | Alle Künstler |
| `/recent` | GET | Zuletzt hinzugefügt |

## Media Server Setup

### Jellyfin
```env
JELLYFIN_URL=http://jellyfin:8096
JELLYFIN_API_KEY=xxx
```
Musik-Library auf `/musik-library` mounten.

### Plex
```env
PLEX_URL=http://plex:32400
PLEX_TOKEN=xxx
```

### Navidrome
```env
NAVIDROME_URL=http://navidrome:4533
SUBSONIC_USER=admin
SUBSONIC_PASS=xxx
```
Musik-Pfad: `/musik-library`

### Kodi
Kodi einfach auf `/musik-library` zeigen lassen.

## Workflow

```
┌─────────────┐     ┌──────────────────┐     ┌─────────────┐
│ Neue Musik  │────▶│ Library Manager  │────▶│  Sortierte  │
│  (Input)    │     │  (Fingerprint)   │     │  Bibliothek │
└─────────────┘     └────────┬─────────┘     └──────┬──────┘
                             │                      │
                    ┌────────▼────────┐    ┌───────▼───────┐
                    │ Jellyfin/Plex   │    │   Navidrome   │
                    │ Library Refresh │    │     Scan      │
                    └─────────────────┘    └───────────────┘
```
