{
  flake.modules.homeManager.zellij = {
    programs.zellij = {
      enable = true;

      layouts = {
        dev = builtins.readFile ./layouts/dev.kdl;
      };
    };
  };
}
