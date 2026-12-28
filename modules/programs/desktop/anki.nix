{
  flake.modules.homeManager.anki = {pkgs, ...}: {
    programs.anki = {
      enable = true;
      # nixpkgs 的 orjson 依赖 meteorjson，Anki 26.11 的离线 wheel 列表遗漏了它。
      package = let
        ankiPkgs = pkgs.extend (_final: prev: {
          anki = prev.anki.overrideAttrs (old: {
            env =
              old.env
              // {
                UV_FIND_LINKS = prev.symlinkJoin {
                  name = "anki-uv-wheels";
                  paths = [old.env.UV_FIND_LINKS prev.anki.python.pkgs.meteorjson.dist];
                };
              };
          });
        });
      in
        ankiPkgs.anki;

      language = "zh_CN";
      answerKeys = [
        {
          ease = 1;
          key = "q";
        }
        {
          ease = 2;
          key = "w";
        }
        {
          ease = 3;
          key = "e";
        }
        {
          ease = 4;
          key = "r";
        }
      ];
      addons = with pkgs.ankiAddons; [
        review-heatmap
      ];
      profiles = {
        "账户 1" = {
          default = true;
          sync.autoSync = true;
        };
      };
    };
  };
}
