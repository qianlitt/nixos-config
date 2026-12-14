{inputs, ...}: {
  flake-file.inputs = {
    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nur-qianlitt = {
      url = "github:qianlitt/nur-packages";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  flake.modules.nixos.nur = {
    nixpkgs.overlays = [inputs.nur.overlays.default];
  };
}
