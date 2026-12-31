{inputs, ...}: {
  flake.modules.nixos."services.honk" = {
    config,
    lib,
    pkgs,
    ...
  }: let
    honk = inputs.daeuniverse.packages.${pkgs.stdenv.hostPlatform.system}.honk;
  in {
    imports = [inputs.daeuniverse.nixosModules.honk];

    assertions = [
      {
        assertion = !config.services.dae.enable;
        message = "Choose only one transparent proxy core.";
      }
    ];
    services.honk-proxy = {
      enable = true;
      # Linux 7.4 rejects memmove in wan_egress_l2. Drop once the official flake includes honk#488.
      package = honk.override {
        src = pkgs.applyPatches {
          inherit (honk) src;
          patches = [
            (pkgs.fetchurl {
              url = "https://github.com/daeuniverse/honk/commit/3fb832b56cb6bdfc20703bf69833b60505960d4c.patch";
              hash = "sha256-oHqgoeiikt2CfFoJMaAH6cMB0TG6DW/zJ4V2Gb6E0vU=";
            })
          ];
        };
      };
      openFirewall.enable = false;
      assetsPath = "/var/lib/geodata/current";
      config = lib.mkIf (config.services.honk-proxy.configFile == null) ''
        ${builtins.readFile ./config/common.dae}
        ${builtins.head (lib.splitString "# Proxy groups" (builtins.readFile ./config/honk.dae))}

        routing {
            fallback: direct
        }
      '';
    };
    systemd.services.honk = {
      serviceConfig = {
        # 官方版本较旧，不能读取完整版创建的新数据库。
        StateDirectory = "honk-official";
        StateDirectoryMode = "0700";
        WorkingDirectory = "/var/lib/honk-official";
        UMask = "0077";
        Restart = "on-failure";
        RestartSec = 10;
        LimitMEMLOCK = "infinity";
        LimitNOFILE = 1048576;
        ExecReload = "${pkgs.coreutils}/bin/kill -HUP $MAINPID";
      };
    };
  };
}
