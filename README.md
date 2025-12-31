<div align="center">
<img src="./.github/assets/media-server.svg" alt="Media server icon" width="200"/>

<p align="center">
  <a href="https://github.com/0xdsqr/media-server-nixos"><img src="https://img.shields.io/badge/github-media--server--nixos-blue?style=for-the-badge&logo=github" alt="GitHub"></a>
  <a href="#"><img src="https://img.shields.io/badge/NixOS-5277C3?style=for-the-badge&logo=nixos&logoColor=white" alt="NixOS"></a>
</p>

**NixOS module for a complete media server stack.**

*Jellyfin, *arr apps, qBittorrent, Home Assistant, and more - all declaratively configured.*
</div>

> **Personal Use / Homelab Only** - This module configures torrent clients and related services. Use at your own risk and ensure compliance with your local laws. For personal homelab use only.

## What's Included

| Service | Port | Description | Default |
|---------|------|-------------|---------|
| Jellyfin | 8096 | Media server (your personal Netflix) | Enabled |
| Prowlarr | 9696 | Indexer manager | Enabled |
| Radarr | 7878 | Movie management | Enabled |
| Sonarr | 8989 | TV show management | Enabled |
| Lidarr | 8686 | Music management | Enabled |
| Bazarr | 6767 | Subtitle management | Enabled |
| qBittorrent | 8080 | Download client | Enabled |
| Home Assistant | 8123 | Home automation hub | Disabled |
| Mosquitto | 1883 | MQTT broker | Disabled |
| Frigate | 5000, 8554 | NVR with object detection | Disabled |

## Installation

Add to your flake inputs:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    media-server.url = "github:0xdsqr/media-server-nixos";
  };

  outputs = { nixpkgs, media-server, ... }: {
    nixosConfigurations.my-server = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        media-server.nixosModules.media-server
        {
          mediaServer.enable = true;
        }
      ];
    };
  };
}
```

## Usage

### Basic (Media Stack Only)

```nix
{
  mediaServer = {
    enable = true;
    dataDir = "/data";  # Base directory for media/downloads
  };
}
```

### With Home Automation

```nix
{
  mediaServer = {
    enable = true;

    # Enable home automation stack
    homeAssistant.enable = true;
    mosquitto.enable = true;  # MQTT broker
    frigate.enable = true;    # NVR with AI detection

    # Add extra Home Assistant integrations
    homeAssistant.extraComponents = [
      "hue"
      "cast"
      "zwave_js"
    ];
  };
}
```

### Selective Services

```nix
{
  mediaServer = {
    enable = true;

    # Disable services you don't need
    lidarr.enable = false;   # No music
    bazarr.enable = false;   # No subtitles

    # Just want a media player?
    prowlarr.enable = false;
    radarr.enable = false;
    sonarr.enable = false;
    qbittorrent.enable = false;
    jellyfin.enable = true;  # Only Jellyfin
  };
}
```

## API Reference

### Options

| Option | Type | Default | Description |
|--------|------|---------|-------------|
| `mediaServer.enable` | bool | `false` | Enable the media server stack |
| `mediaServer.dataDir` | path | `/data` | Base directory for media and downloads |
| `mediaServer.mediaGroup` | string | `"media"` | Group for shared file permissions |
| `mediaServer.openFirewall` | bool | `true` | Open firewall ports for enabled services |

### Service Toggles

| Option | Default | Description |
|--------|---------|-------------|
| `jellyfin.enable` | `true` | Jellyfin media server |
| `prowlarr.enable` | `true` | Indexer manager |
| `radarr.enable` | `true` | Movie management |
| `sonarr.enable` | `true` | TV show management |
| `lidarr.enable` | `true` | Music management |
| `bazarr.enable` | `true` | Subtitle management |
| `qbittorrent.enable` | `true` | Download client |
| `homeAssistant.enable` | `false` | Home Assistant |
| `homeAssistant.extraComponents` | `[]` | Additional HA components |
| `mosquitto.enable` | `false` | MQTT broker |
| `frigate.enable` | `false` | NVR with object detection |

## Directory Structure

The module creates this directory structure under `dataDir`:

```
/data/
├── downloads/
│   ├── complete/      # Finished downloads
│   └── incomplete/    # In-progress downloads
└── media/
    ├── movies/        # Radarr manages this
    ├── tv/            # Sonarr manages this
    └── music/         # Lidarr manages this
```

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     DISCOVERY LAYER                         │
│  ┌──────────┐                                               │
│  │ Prowlarr │ ← Manages indexers for all *arr apps          │
│  │  :9696   │                                               │
│  └────┬─────┘                                               │
├───────┼─────────────────────────────────────────────────────┤
│       │           MANAGEMENT LAYER                          │
│       ▼                                                     │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐     │
│  │  Radarr  │  │  Sonarr  │  │  Lidarr  │  │  Bazarr  │     │
│  │  :7878   │  │  :8989   │  │  :8686   │  │  :6767   │     │
│  │  Movies  │  │ TV Shows │  │  Music   │  │Subtitles │     │
│  └────┬─────┘  └────┬─────┘  └────┬─────┘  └──────────┘     │
│       └─────────────┼───────────────┘                       │
├─────────────────────┼───────────────────────────────────────┤
│                     │       DOWNLOAD LAYER                  │
│                     ▼                                       │
│              ┌─────────────┐                                │
│              │ qBittorrent │ → /data/downloads/             │
│              │    :8080    │                                │
│              └─────────────┘                                │
├─────────────────────────────────────────────────────────────┤
│                        MEDIA LAYER                          │
│                                                             │
│  /data/media/movies    /data/media/tv    /data/media/music  │
│                                                             │
│              ┌──────────┐                                   │
│              │ Jellyfin │ ← Watch everything here           │
│              │  :8096   │                                   │
│              └──────────┘                                   │
├─────────────────────────────────────────────────────────────┤
│                   HOME AUTOMATION (optional)                │
│                                                             │
│  ┌──────────────┐  ┌───────────┐  ┌─────────┐               │
│  │Home Assistant│  │ Mosquitto │  │ Frigate │               │
│  │    :8123     │  │   :1883   │  │  :5000  │               │
│  │  Control Hub │  │   MQTT    │  │   NVR   │               │
│  └──────────────┘  └───────────┘  └─────────┘               │
└─────────────────────────────────────────────────────────────┘
```

## Setup Guide

After deploying, configure services in this order:

1. **qBittorrent** (`:8080`) - Set download paths
2. **Prowlarr** (`:9696`) - Add indexers
3. **Radarr/Sonarr/Lidarr** - Connect to Prowlarr + qBittorrent
4. **Bazarr** (`:6767`) - Connect to Radarr/Sonarr
5. **Jellyfin** (`:8096`) - Add media libraries
6. **Home Assistant** (`:8123`) - Optional, configure integrations

## Contributing

Sure! Open an issue or fork and submit a PR.

## License

MIT - Do whatever you want with it.
