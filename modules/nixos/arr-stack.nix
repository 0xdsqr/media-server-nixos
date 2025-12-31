# *arr stack - Prowlarr, Radarr, Sonarr, Lidarr, Bazarr
{
  config,
  lib,
  ...
}:
let
  cfg = config.mediaServer;
in
{
  config = lib.mkIf cfg.enable {
    # Prowlarr - Indexer manager (port 9696)
    services.prowlarr = lib.mkIf cfg.prowlarr.enable {
      enable = true;
    };

    # Radarr - Movies (port 7878)
    services.radarr = lib.mkIf cfg.radarr.enable {
      enable = true;
      group = cfg.mediaGroup;
    };

    # Sonarr - TV Shows (port 8989)
    services.sonarr = lib.mkIf cfg.sonarr.enable {
      enable = true;
      group = cfg.mediaGroup;
    };

    # Lidarr - Music (port 8686)
    services.lidarr = lib.mkIf cfg.lidarr.enable {
      enable = true;
      group = cfg.mediaGroup;
    };

    # Bazarr - Subtitles (port 6767)
    services.bazarr = lib.mkIf cfg.bazarr.enable {
      enable = true;
      group = cfg.mediaGroup;
    };
  };
}
