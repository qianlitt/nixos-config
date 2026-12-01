{
  flake.modules.homeManager.obsidian = {pkgs, ...}: {
    programs.obsidian = {
      enable = true;
      # 使用 obsidian 兼容的 electron
      package = pkgs.obsidian.override {electron = pkgs.electron_43;};
      cli.enable = true;
    };
  };
}
