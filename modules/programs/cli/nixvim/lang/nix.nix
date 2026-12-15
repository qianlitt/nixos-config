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
          settings.nixd.formatting.command = ["alejandra"];
          before_init.__raw = ''
            function(_, cfg)
              local root = cfg.root_dir
              local host = vim.uv.os_gethostname()
              if not root or not vim.uv.fs_stat(root .. "/flake.nix") then return end
              local hosts = root .. "/modules/hosts"
              if not vim.uv.fs_stat(hosts) then return end
              for dir in vim.fs.dir(hosts) do
                if vim.endswith(dir, "-" .. host) then
                  local flake = "(builtins.getFlake " .. vim.json.encode(root):gsub("%$", "\\$") .. ")"
                  local options = flake .. ".nixosConfigurations." .. vim.json.encode(host) .. ".options"
                  cfg.settings.nixd.options = {
                    nixos = { expr = options },
                    ["home-manager"] = { expr = options .. ".home-manager.users.type.getSubOptions []" },
                  }
                  break
                end
              end
            end
          '';
        };
      };
      extraPackages = [pkgs.statix pkgs.deadnix];
      autoCmd = [
        {
          event = "FileType";
          pattern = "nix";
          callback.__raw = ''
            function(event)
              vim.keymap.set("n", "<leader>cn", function()
                require("lint").try_lint("deadnix")
              end, { buffer = event.buf, desc = "Check Unused Nix Bindings" })
            end
          '';
        }
      ];
      plugins = {
        lint.lintersByFt.nix = ["statix"];
        conform-nvim.settings = {
          formatters_by_ft.nix = ["alejandra"];
          formatters.alejandra.command = lib.getExe pkgs.alejandra;
        };
        treesitter.grammarPackages = lib.mkAfter (with builtGrammars; [nix]);
      };
    };
  };
}
