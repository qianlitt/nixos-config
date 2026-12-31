{inputs, ...}: {
  flake.modules.nixos.rin = {
    config,
    lib,
    ...
  }: let
    service = "honk"; # dae 或 honk
    option =
      if service == "honk"
      then "honk-proxy"
      else "dae";

    read = file: builtins.readFile (inputs.self.factory.root "modules/services/dae/config/${file}.dae");

    # 按 hosts/rin.yaml 中已有的密钥选择 "node" 和/或 "subscription"。
    secretSections = ["subscription"];
    key = section: "services/${service}/${section}";
  in {
    imports =
      with inputs.self.lib.modules;
      with inputs.self.factory; [
        nixos."services.${service}"

        (geodataUpdater {
          inherit service;
          source = "loyalsoldier";
          required = true;
        })
      ];

    config = lib.mkIf (secretSections != []) {
      sops.secrets = lib.genAttrs (map key secretSections) (_: {
        sopsFile = "${inputs.self.inputs.secrets}/hosts/rin.yaml";
      });
      sops.templates."config.dae" = {
        content = lib.mkMerge [
          (lib.mkBefore (read "common"))
          (read service)

          (lib.mkAfter (
            lib.concatMapStringsSep "\n" (section: ''
              ${section} {
                ${config.sops.placeholder.${key section}}
              }
            '')
            secretSections
          ))

          (lib.mkOrder 2000 (read "routing"))
        ];
        restartUnits = ["${service}.service"];
      };

      services.${option}.configFile = config.sops.templates."config.dae".path;
      systemd.services.${service}.after = ["sops-install-secrets.service"];
    };
  };
}
