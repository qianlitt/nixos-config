{inputs, ...}: {
  flake.modules.nixos.rin = {
    config,
    lib,
    ...
  }: let
    # 按 hosts/rin.yaml 中已有的密钥选择 "node" 和/或 "subscription"。
    secretSections = ["subscription"];
    key = section: "services/dae/${section}";
  in {
    imports =
      with inputs.self.lib.modules;
      with inputs.self.factory; [
        nixos."services.dae"

        (geodataUpdater {
          service = "dae";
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
          (
            lib.mkBefore
            (builtins.readFile (inputs.self.factory.root "modules/services/dae/common.dae"))
          )

          (builtins.readFile (inputs.self.factory.root "modules/services/dae/dae.dae"))

          (lib.mkAfter (
            lib.concatMapStringsSep "\n" (section: ''
              ${section} {
                ${config.sops.placeholder.${key section}}
              }
            '')
            secretSections
          ))

          # (lib.mkOrder 2000 (builtins.readFile ./rin.dae))
        ];
        restartUnits = ["dae.service"];
      };

      services.dae.configFile = config.sops.templates."config.dae".path;
      systemd.services.dae.after = ["sops-install-secrets.service"];
    };
  };
}
