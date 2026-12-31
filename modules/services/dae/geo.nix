{lib, ...}: {
  flake.factory.geodataUpdater = {
    service,
    source,
    required ? false,
  }: {pkgs, ...}: let
    repos = {
      loyalsoldier = "Loyalsoldier/v2ray-rules-dat";
      metacubex = "MetaCubeX/meta-rules-dat";
    };
    repo = repos.${source} or (throw "Unsupported Geo source: ${source}");
    baseUrl = "https://raw.githubusercontent.com/${repo}/release";

    unit = "${service}.service";
    job = action: {
      description = "Proxy geodata (${action})";
      wants = ["network-online.target"];
      after = ["network-online.target"];
      path = [pkgs.coreutils pkgs.curl pkgs.systemd];
      environment = {
        GEOSITE_URL = "${baseUrl}/geosite.dat";
        GEOIP_URL = "${baseUrl}/geoip.dat";
        PROXY_UNIT = unit;
      };
      serviceConfig = {
        Type = "oneshot";
        StateDirectory = "geodata";
        WorkingDirectory = "/var/lib/geodata";
        TimeoutStartSec = "8min";
        ProtectSystem = "strict";
        ProtectHome = true;
        PrivateTmp = true;
        NoNewPrivileges = true;
      };
      script = builtins.readFile ./geodata-update.sh;
      scriptArgs = action;
    };
  in {
    systemd = {
      services.geodata-init =
        job "init"
        // {
          before = lib.optional required unit;
          wantedBy = lib.optional (!required) "multi-user.target";
          requiredBy = lib.optional required unit;
        };
      services.geodata-update =
        job "update"
        // {
          after = ["network-online.target" "geodata-init.service" unit];
        };
      timers.geodata-update = {
        wantedBy = ["timers.target"];
        timerConfig = {
          OnCalendar = "daily";
          RandomizedDelaySec = "30min";
          Persistent = true;
        };
      };
    };
  };
}
