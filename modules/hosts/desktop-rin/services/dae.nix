{inputs, ...}: {
  flake.modules.nixos.rin = {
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
  };
}
