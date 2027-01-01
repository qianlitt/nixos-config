# Repository Guidelines

## Project Structure and Module Organization

This NixOS and Home Manager flake uses flake-parts and `import-tree` to load `modules/`. Put reusable configuration in `modules/system/`, `modules/services/`, or `modules/programs/`. Compose shared defaults in `modules/profiles/` and keep machine-specific settings in `modules/hosts/`. Host directories use `<purpose>-<hostname>`, such as `desktop-rin` and `server-frieren`. Shared user definitions live in `modules/users/`. Keep supporting files next to the module that uses them, as with `modules/programs/cli/zellij/layouts/`. See `docs/architecture.md` for how the flake assembles configurations.

Maintain custom packages and overlays in `qianlitt/nur-packages` and consume them through the `nur-qianlitt` input. After upstream changes merge, run `nix flake update nur-qianlitt` in this repository. Enable each overlay in the module that needs it. For example, the Fcitx5 module sets `nixpkgs.overlays = [inputs.nur-qianlitt.overlays.fcitx5];`.

## Build and Development Commands

- `nix develop` opens the default shell with Nix tooling and Git hooks.
- `nix fmt -- path/to/module.nix` formats a changed Nix file with Alejandra.
- `nix run .#write-flake` regenerates `flake.nix` after you change `flake-file.inputs` in the declaring modules.
- `nix build .#nixosConfigurations.rin.config.system.build.toplevel` builds the `rin` system without activating it. Substitute `frieren` to build the server.
- `sudo nixos-rebuild switch --flake .#rin` builds and activates the configuration on the intended host.

## Coding Style and Validation

Use two spaces for Nix indentation, LF line endings, and a final newline. Register reusable modules under `flake.modules.<class>.<name>` and reference them through `self.lib.modules` or `inputs.self.lib.modules`. Add new Nix files to the Git index before evaluating the flake so Nix can see them.

Run `nix flake check --show-trace` to match CI. The configured hooks run Alejandra, Deadnix, and Statix. Build the affected host and build both hosts for shared changes. For service or desktop changes, exercise the affected behavior on the relevant host and record the result.

## Commits and Pull Requests

Follow the Git history with short subjects such as `fix: 修复网卡故障` or `chore(nix): update flake.lock`. In pull requests, explain the change, name the affected hosts, and report the checks and builds you ran. Link any related issue and include screenshots when they clarify a visible desktop change.

## Secrets

Use SOPS for values under `secrets/` and follow `docs/sops.md` for recipient selection. Keep plaintext secrets and private age keys out of Git and the Nix store.
