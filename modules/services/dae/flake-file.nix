{
  flake-file.inputs.daeuniverse = {
    url = "github:daeuniverse/flake.nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };
}
