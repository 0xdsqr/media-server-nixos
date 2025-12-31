lib: {
  mediaServerOptions = {
    enable = lib.mkEnableOption "media server stack (Jellyfin, *arr apps, qBittorrent)";

    mediaGroup = lib.mkOption {
      type = lib.types.str;
      default = "media";
      description = "Group for shared media file permissions";
    };

    dataDir = lib.mkOption {
      type = lib.types.path;
      default = "/data";
      description = "Base directory for media and downloads";
    };

    openFirewall = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Open firewall ports for all enabled services";
    };

    # Jellyfin - Media server (port 8096)
    jellyfin = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable Jellyfin media server";
      };
    };

    # Prowlarr - Indexer manager (port 9696)
    prowlarr = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable Prowlarr indexer manager";
      };
    };

    # Radarr - Movies (port 7878)
    radarr = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable Radarr (movies)";
      };
    };

    # Sonarr - TV Shows (port 8989)
    sonarr = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable Sonarr (TV shows)";
      };
    };

    # Lidarr - Music (port 8686)
    lidarr = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable Lidarr (music)";
      };
    };

    # Bazarr - Subtitles (port 6767)
    bazarr = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable Bazarr (subtitles)";
      };
    };

    # qBittorrent - Download client (port 8080)
    qbittorrent = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable qBittorrent download client";
      };
    };

    # Home Assistant - Home automation (port 8123)
    homeAssistant = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Enable Home Assistant";
      };
      extraComponents = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Additional Home Assistant components to enable (e.g. zwave_js)";
        example = [
          "zwave_js"
          "hue"
          "cast"
        ];
      };
    };

    # Mosquitto - MQTT broker (port 1883)
    mosquitto = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Enable Mosquitto MQTT broker";
      };
    };

    # Frigate - NVR with object detection (port 5000, rtsp 8554)
    frigate = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Enable Frigate NVR with realtime object detection";
      };
    };
  };
}
