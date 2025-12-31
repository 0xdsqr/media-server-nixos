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
  options.mediaServer = (import ../../config.nix lib).mediaServerOptions;

  imports = [
    (import ./media.nix)
    (import ./arr-stack.nix)
    (import ./downloads.nix)
    (import ./home-automation.nix)
  ];

  config = lib.mkIf cfg.enable {
    # Create shared media group
    users.groups.${cfg.mediaGroup} = { };

    # Create directory structure
    systemd.tmpfiles.rules = [
      "d ${cfg.dataDir}/media 0775 root ${cfg.mediaGroup} -"
      "d ${cfg.dataDir}/media/movies 0775 root ${cfg.mediaGroup} -"
      "d ${cfg.dataDir}/media/tv 0775 root ${cfg.mediaGroup} -"
      "d ${cfg.dataDir}/media/music 0775 root ${cfg.mediaGroup} -"
      "d ${cfg.dataDir}/downloads 0775 root ${cfg.mediaGroup} -"
      "d ${cfg.dataDir}/downloads/complete 0775 root ${cfg.mediaGroup} -"
      "d ${cfg.dataDir}/downloads/incomplete 0775 root ${cfg.mediaGroup} -"
    ];

    # Firewall ports
    networking.firewall.allowedTCPPorts = lib.mkIf cfg.openFirewall (
      lib.flatten [
        (lib.optional cfg.jellyfin.enable 8096)
        (lib.optional cfg.prowlarr.enable 9696)
        (lib.optional cfg.radarr.enable 7878)
        (lib.optional cfg.sonarr.enable 8989)
        (lib.optional cfg.lidarr.enable 8686)
        (lib.optional cfg.bazarr.enable 6767)
        (lib.optional cfg.qbittorrent.enable 8080)
        (lib.optional cfg.homeAssistant.enable 8123)
        (lib.optional cfg.mosquitto.enable 1883)
        (lib.optionals cfg.frigate.enable [
          5000
          8554
        ])
      ]
    );
  };
}
