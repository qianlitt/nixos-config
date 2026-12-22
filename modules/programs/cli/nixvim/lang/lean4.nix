{
  flake.modules.homeManager."nixvim.language" = {
    programs.nixvim = {
      plugins = {
        lean = {
          enable = true;
          settings.mappings = true;
        };
        conform-nvim.settings.formatters_by_ft.lean = ["trim_whitespace"];
      };

      # 优先使用项目 devShell 或 Elan 提供的 Lean 和 Lake。
      dependencies.lean.packageFallback = true;
    };
  };
}
