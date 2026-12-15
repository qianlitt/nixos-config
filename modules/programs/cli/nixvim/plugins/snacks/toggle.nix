{
  flake.modules.homeManager."nixvim.plugins" = {
    programs.nixvim.extraConfigLua = builtins.readFile ./toggle.lua;
  };
}
