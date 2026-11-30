{
  flake.modules.homeManager.zen-browser = {pkgs, ...}: {
    programs.zen-browser.profiles.default.search = {
      force = true;
      default = "google";
      privateDefault = "google";
      engines = let
        nixSnowflakeIcon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
      in {
        "Nix Packages" = {
          urls = [
            {
              template = "https://search.nixos.org/packages";
              params = [
                {
                  name = "type";
                  value = "packages";
                }
                {
                  name = "channel";
                  value = "unstable";
                }
                {
                  name = "query";
                  value = "{searchTerms}";
                }
              ];
            }
          ];
          icon = nixSnowflakeIcon;
          definedAliases = ["np"];
        };
        "Nix Options" = {
          urls = [
            {
              template = "https://search.nixos.org/options";
              params = [
                {
                  name = "channel";
                  value = "unstable";
                }
                {
                  name = "query";
                  value = "{searchTerms}";
                }
              ];
            }
          ];
          icon = nixSnowflakeIcon;
          definedAliases = ["nop"];
        };
        "Home Manager Options" = {
          urls = [
            {
              template = "https://home-manager-options.extranix.com/";
              params = [
                {
                  name = "query";
                  value = "{searchTerms}";
                }
                {
                  name = "release";
                  value = "master"; # unstable
                }
              ];
            }
          ];
          icon = nixSnowflakeIcon;
          definedAliases = ["hmop"];
        };
        "GitHub repo" = {
          urls = [
            {
              template = "https://github.com/search/";
              params = [
                {
                  name = "q";
                  value = "{searchTerms}";
                }
                {
                  name = "type";
                  value = "repositories";
                }
              ];
            }
          ];
          definedAliases = ["gh"];
        };
        "DuckDuckGo" = {
          urls = [
            {
              template = "https://duckduckgo.com";
              params = [
                {
                  name = "q";
                  value = "{searchTerms}";
                }
              ];
            }
          ];
          definedAliases = ["@ddg"];
        };
        "Galgame" = {
          urls = [
            {
              template = "https://www.searchgal.top";
              params = [
                {
                  name = "s";
                  value = "{searchTerms}";
                }
              ];
            }
          ];
          definedAliases = ["gal"];
        };

        bing.metaData.hidden = "true";
      };
    };
  };
}
