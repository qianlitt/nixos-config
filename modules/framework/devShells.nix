{inputs, ...}: {
  imports = [
    inputs.git-hooks.flakeModule
  ];

  flake-file.inputs = {
    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  perSystem = {
    config,
    pkgs,
    ...
  }: let
    defaultShell = pkgs.mkShell {
      inputsFrom = [
        config.pre-commit.devShell
      ];

      packages = with pkgs; [
        # Git
        git

        # Nix
        nil
        nixd
        alejandra
        deadnix
        statix
        nurl
        mcp-nixos

        # Secrets
        age
        sops
      ];
    };

    # Zellij Layout
    zellijLayout = pkgs.writeText "nix-dev-layout.kdl" ''
      layout {
        default_tab_template {
          pane size=1 borderless=true {
            plugin location="zellij:tab-bar"
          }
          children
          pane size=2 borderless=true {
            plugin location="zellij:status-bar"
          }
        }

        tab name="Code" {
          pane split_direction="vertical" {
            pane name="Editor" size="60%" command="$EDITOR"

            pane size="40%" stacked=true {
              pane name="Claude Code" command="claude"
              pane name="Codex" command="codex"
            }
          }
        }
        tab name="Build & Debug" {
          pane split_direction="vertical" {
            pane name="Check" command="nix" {
              args "flake" "check"
              start_suspended true
            }
            pane split_direction="horizontal" {
              pane command="sudo" {
                args "nixos-rebuild" "build" "--flake" "."
                start_suspended true
              }
              pane command="sudo" {
                args "nixos-rebuild" "switch" "--flake" "."
                start_suspended true
              }
            }
          }
          floating_panes {
            pane command="nix" { args "repl" "-f" "<nixpkgs>"; }
            pane command="nix" { args "repl" "."; }
          }
        }
        tab name="Git" {
          pane stacked=true {
            pane name="LazyGit" focus=true command="lazygit"
            pane name="Hunk" command="hunk" { args "diff" "--watch"; }
          }
        }
      }
    '';
    zjl = pkgs.writeShellApplication {
      name = "zjl";

      runtimeInputs = with pkgs; [
        zellij
      ];

      text = ''
        if [ -n "''${ZELLIJ:-}" ]; then
          echo "Already inside a Zellij session." >&2
          exit 1
        fi

        session_name="$(basename "$PWD")"
        session_name="''${session_name//[!a-zA-Z0-9_-]/_}"

        if [ -z "$session_name" ]; then
          session_name="zellij"
        fi

        exec zellij --layout "${zellijLayout}" attach --create "$session_name"
      '';
    };
  in {
    pre-commit = {
      settings = {
        hooks = {
          # Nix Formatter
          alejandra.enable = true;

          # Nix Linter
          deadnix.enable = true;
          statix.enable = true;
        };
      };
    };

    devShells = {
      default = defaultShell;

      withZellij = pkgs.mkShell {
        inputsFrom = [defaultShell];

        packages = with pkgs; [
          zjl
        ];
      };
    };

    formatter = pkgs.alejandra;
  };
}
