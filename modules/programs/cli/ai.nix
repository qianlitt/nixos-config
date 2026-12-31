{inputs, ...}: {
  flake-file.inputs = {
    llm-agents.url = "github:numtide/llm-agents.nix";
  };

  flake.modules.nixos.ai = {lib, ...}: {
    # llm-agents 缓存
    nix.settings = {
      substituters = lib.mkOrder 700 ["https://cache.numtide.com"];
      trusted-public-keys = [
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      ];
    };
  };

  flake.modules.homeManager.ai = {pkgs, ...}: let
    system = pkgs.stdenv.hostPlatform.system;
  in {
    # llm-agents.nix: https://github.com/numtide/llm-agents.nix
    home.packages =
      (with pkgs; [uv nodejs]) # MCP Dependencise
      ++ (with inputs.llm-agents.packages.${system}; [
        # AI Coding Agents
        claude-code
        (chatgpt.override {
          # Wayland 会话下通过 text-input-v3 连接 Fcitx5，避免走 XWayland。
          commandLineArgs = "\${WAYLAND_DISPLAY:+--ozone-platform=wayland --enable-wayland-ime --wayland-text-input-version=3}";
        })
        codex
        dsh

        # Utilities
        cc-switch-cli
      ])
      ++ [inputs.nur-qianlitt.packages.${system}.learnharness];
  };
}
