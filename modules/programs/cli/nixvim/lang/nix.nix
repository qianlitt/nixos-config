{
  flake.modules.homeManager."nixvim.language" = {
    config,
    lib,
    pkgs,
    ...
  }: let
    inherit (config.programs.nixvim.plugins.treesitter.package) builtGrammars;
  in {
    programs.nixvim = {
      lsp.servers.nixd = {
        enable = true;
        config = {
          cmd = ["nixd"];
          filetypes = ["nix"];
          root_markers = ["flake.nix" ".git"];
          settings = {
            nixd = {
              nixpkgs.expr = "import (builtins.getFlake (builtins.toString ./.)).inputs.nixpkgs { }";
              formatting.command = ["alejandra"];
              options = {
                nixos.expr = ''
                  let
                    hostname = builtins.replaceStrings ["\n"] [""] (builtins.readFile /etc/hostname);
                  in
                    (builtins.getFlake (builtins.toString ./.)).nixosConfigurations.''${hostname}.options
                '';
                home-manager.expr = ''
                  let
                    hostname = builtins.replaceStrings ["\n"] [""] (builtins.readFile /etc/hostname);
                  in
                    (builtins.getFlake (builtins.toString ./.)).nixosConfigurations.''${hostname}.options.home-manager.users.type.getSubOptions []
                '';
              };
            };
          };
        };
      };
      plugins = {
        conform-nvim.settings = {
          formatters_by_ft.nix = ["alejandra"];
          formatters.alejandra.command = lib.getExe pkgs.alejandra;
        };
        treesitter.grammarPackages = lib.mkAfter (with builtGrammars; [nix]);
      };
    };
  };
}
