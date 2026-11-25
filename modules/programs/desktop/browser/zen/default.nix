{inputs, ...}: {
  flake-file.inputs = {
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
  };

  flake.modules.homeManager.zen-browser = {
    imports = [
      inputs.zen-browser.homeModules.twilight
    ];

    programs.zen-browser = {
      enable = true;
      languagePacks = ["zh-CN"];

      setAsDefaultBrowser = true;
      enablePrivateDesktopEntry = true;

      profiles.default = {
        settings = {
          "zen.workspaces.continue-where-left-off" = true;
          "zen.workspaces.natural-scroll" = true;

          "zen.view.compact.animate-sidebar" = false;
          "zen.view.compact.hide-tabbar" = true;
          "zen.view.compact.hide-toolbar" = true;
          "zen.view.sidebar-expanded" = true;
          "zen.view.use-single-toolbar" = false;

          "zen.welcome-screen.seen" = true;
          "zen.urlbar.behavior" = "float";
          "zen.theme.hide-unified-extensions-button" = true;
        };

        presets.betterfox.enable = true;
      };
    };
  };
}
