# Home automation - Home Assistant, Mosquitto, Frigate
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
    # Home Assistant - Home automation (port 8123)
    services.home-assistant = lib.mkIf cfg.homeAssistant.enable {
      enable = true;
      extraComponents =
        [
          # Required for onboarding
          "analytics"
          "google_translate"
          "met"
          "radio_browser"
          "shopping_list"
          # Recommended for performance
          "isal"
        ]
        ++ (lib.optional cfg.mosquitto.enable "mqtt")
        ++ (lib.optional cfg.frigate.enable "frigate")
        ++ cfg.homeAssistant.extraComponents;
      config = {
        default_config = { };
      };
    };

    # Mosquitto - MQTT broker (port 1883)
    services.mosquitto = lib.mkIf cfg.mosquitto.enable {
      enable = true;
      listeners = [
        {
          port = 1883;
          settings.allow_anonymous = true;
          acl = [ "topic readwrite #" ];
        }
      ];
    };

    # Frigate - NVR with object detection (port 5000, rtsp 8554)
    services.frigate = lib.mkIf cfg.frigate.enable {
      enable = true;
      hostname = "frigate";
      settings = {
        mqtt = lib.mkIf cfg.mosquitto.enable {
          enabled = true;
          host = "localhost";
          port = 1883;
        };
        cameras = { };
      };
    };
  };
}
