{
  flake.modules.homeManager.zen-browser = {config, ...}: {
    programs.zen-browser.profiles.default = {
      spacesForce = true;
      pinsForce = true;

      # $HOME/.zen/<profiles>/places.sqlite
      spaces = let
        containers = config.programs.zen-browser.profiles."default".containers;
      in {
        "Space" = {
          id = "51c83e07-2c63-43ac-b42b-d9cfda4c8bd8";
          icon = "🏠️";
          position = 1000;
          container = containers."私人".id;
          theme = {
            type = "gradient";
            colors = [
              {
                red = 24;
                green = 15;
                blue = 36;
                custom = false;
                algorithm = "floating";
                lightness = 10;
                position = {
                  x = 171;
                  y = 72;
                };
                type = "explicit-lightness";
              }
            ];
          };

          pins = {
            "BiliBili" = {
              id = "2ef64025-3f13-4061-b6ca-c8712494a9c9";
              url = "https://www.bilibili.com/";
              position = 101;
            };
          };
        };
        "Work" = {
          id = "54b759e9-22cb-499d-ba52-3e3e2bfd1644";
          icon = "chrome://browser/skin/zen-icons/selectable/terminal.svg";
          position = 1001;
          container = containers."办公".id;
          theme = {
            type = "gradient";
            colors = [
              {
                red = 114;
                green = 192;
                blue = 141;
                custom = false;
                algorithm = "analogous";
                lightness = 60;
                position = {
                  x = 93;
                  y = 254;
                };
                type = "explicit-lightness";
              }
              {
                red = 121;
                green = 177;
                blue = 185;
                custom = false;
                algorithm = "analogous";
                lightness = 60;
                position = {
                  x = 55;
                  y = 165;
                };
                type = "explicit-lightness";
              }
              {
                red = 157;
                green = 199;
                blue = 107;
                custom = false;
                algorithm = "analogous";
                lightness = 60;
                position = {
                  x = 185;
                  y = 282;
                };
                type = "explicit-lightness";
              }
            ];
          };

          pins = {
            "GitHub" = {
              id = "c83b3e8d-4e82-4d6f-a47a-b0f0f39a0c90";
              url = "https://www.github.com/";
              position = 101;
            };
            "My Git" = {
              id = "cac40565-807c-4a1c-b111-9777c47bb75c";
              url = "https://git.lan.1806016.xyz";
              position = 102;
            };

            "AI" = {
              id = "a9a4be0c-a64f-4d7e-8800-2b938283127b";
              folderIcon = "🧠";
              isGroup = true;
              editedTitle = true;
              position = 200;

              pins = {
                "GPT" = {
                  id = "48ca553b-a4ff-4011-9539-ec10e6053d6f";
                  url = "https://chat.openai.com/";
                  position = 201;
                };
                "deepseek" = {
                  id = "24e45f48-3681-41e9-ab1a-feaa18dc535e";
                  url = "https://chat.deepseek.com/";
                  position = 202;
                };
              };
            };

            "translate" = {
              id = "c7a5dc9f-ecfc-4ae0-a781-95c799fe88a3";
              url = "https://fanyi.youdao.com/#/TextTranslate";
              position = 301;
            };
          };
        };
        "Research" = {
          id = "ec287d7f-d910-4860-b400-513f269dee77";
          icon = "🔎";
          position = 1002;
          container = containers."私人".id;
          theme = {
            type = "gradient";
            colors = [
              {
                red = 230;
                green = 178;
                blue = 223;
                custom = false;
                algorithm = "analogous";
                lightness = 80;
                position = {
                  x = 236;
                  y = 111;
                };
                type = "explicit-lightness";
              }
              {
                red = 234;
                green = 175;
                blue = 174;
                custom = false;
                algorithm = "analogous";
                lightness = 80;
                position = {
                  x = 256;
                  y = 183;
                };
                type = "explicit-lightness";
              }
              {
                red = 198;
                green = 181;
                blue = 227;
                custom = false;
                algorithm = "analogous";
                lightness = 80;
                position = {
                  x = 168;
                  y = 80;
                };
                type = "explicit-lightness";
              }
            ];
          };
        };
      };
    };
  };
}
