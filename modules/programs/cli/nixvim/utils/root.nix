{
  flake.modules.homeManager."nixvim.base" = {
    programs.nixvim = {
      extraFiles."lua/nixvim/root.lua".source = ./root.lua;
      userCommands.NixvimRoot = {
        command.__raw = ''
          function()
            local path, source = require("nixvim.root").get()
            print(("%s (%s)"):format(path, source))
          end
        '';
        desc = "Show project root and detection source";
      };
    };
  };
}
