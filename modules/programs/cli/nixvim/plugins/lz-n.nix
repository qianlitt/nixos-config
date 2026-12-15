# lz.n - lazy loader
{
  flake.modules.homeManager."nixvim.plugins" = {
    programs.nixvim.plugins = {
      lz-n.enable = true;
      lzn-auto-require.enable = true;
    };
  };
}
