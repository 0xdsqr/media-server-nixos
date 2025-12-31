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

    # Pre-create qBittorrent config directory
    systemd.tmpfiles.settings."qbittorrent" = {
      "/var/lib/qbittorrent/.config/qBittorrent".d = {
        user = "qbittorrent";
        group = cfg.mediaGroup;
        mode = "0755";
      };
    };

    # Initial config with known password (adminadmin - change after first login)
    environment.etc."qbittorrent-init-config.conf".text = ''
      [Preferences]
      WebUI\Username=admin
      WebUI\Password_PBKDF2="@ByteArray(ARQ77eY1NUZaQsuDHbIMCA==:0WMRkYTUWVT9wVvdDtHAjU9b3b7uB8NR1Gez9bujMCFnbr4CaLrNcFhEMAAZpA6kduOQbvCZq5JCcfPzTEzUEg==)"

      [BitTorrent]
      Session\DefaultSavePath=${cfg.dataDir}/downloads/complete
      Session\TempPath=${cfg.dataDir}/downloads/incomplete
      Session\TempPathEnabled=true
    '';

    systemd.services.qbittorrent = {
      description = "qBittorrent-nox";
      after = [ "network.target" ];
      wantedBy = [ "multi-user.target" ];
      preStart = ''
        CONFIG_DIR="/var/lib/qbittorrent/.config/qBittorrent"
        CONFIG_FILE="$CONFIG_DIR/qBittorrent.conf"
        if [ ! -f "$CONFIG_FILE" ]; then
          mkdir -p "$CONFIG_DIR"
          cp /etc/qbittorrent-init-config.conf "$CONFIG_FILE"
          chown -R qbittorrent:${cfg.mediaGroup} "$CONFIG_DIR"
        fi
      '';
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
