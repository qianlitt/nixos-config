{
  flake.modules.homeManager."nixvim.plugins" = {
    programs.nixvim.plugins.telescope = {
      enable = true;
      lazyLoad.settings.cmd = "Telescope";
    };
  };
}
