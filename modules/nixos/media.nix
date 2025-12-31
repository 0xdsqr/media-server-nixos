# Jellyfin - Media server (port 8096)
{
  config,
  lib,
  ...
}:
let
  cfg = config.mediaServer;
in
{
  config = lib.mkIf (cfg.enable && cfg.jellyfin.enable) {
    services.jellyfin = {
      enable = true;
      group = cfg.mediaGroup;
    };
  };
}
