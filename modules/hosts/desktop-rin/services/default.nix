{inputs, ...}: {
  flake.modules.nixos.rin = {
    imports = with inputs.self.lib.modules; [
      nixos."services.dae"
      nixos."services.printing"
    ];
  };
}
