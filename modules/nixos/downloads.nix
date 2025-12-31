# qBittorrent - Download client (port 8080)
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.mediaServer;
in
{
  config = lib.mkIf (cfg.enable && cfg.qbittorrent.enable) {
    users.users.qbittorrent = {
      isSystemUser = true;
      group = cfg.mediaGroup;
      home = "/var/lib/qbittorrent";
      createHome = true;
    };

    systemd.services.qbittorrent = {
      description = "qBittorrent-nox";
      after = [ "network.target" ];
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        ExecStart = "${pkgs.qbittorrent-nox}/bin/qbittorrent-nox --webui-port=8080 --confirm-legal-notice";
        User = "qbittorrent";
        Group = cfg.mediaGroup;
        StateDirectory = "qbittorrent";
        Restart = "on-failure";
      };
    };
  };
}
