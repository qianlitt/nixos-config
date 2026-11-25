{
  flake.modules.homeManager.zen-browser = {
    programs.zen-browser.profiles.default = {
      containersForce = true;
      containers = {
        "私人" = {
          icon = "fingerprint";
          color = "purple";
          id = 1;
        };
        "办公" = {
          color = "orange";
          icon = "briefcase";
          id = 2;
        };
        "金融" = {
          color = "green";
          icon = "dollar";
          id = 3;
        };
        "购物" = {
          color = "pink";
          icon = "cart";
          id = 4;
        };
      };
    };
  };
}
