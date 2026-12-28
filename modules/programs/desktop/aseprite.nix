{
  flake.modules.homeManager.aseprite = {pkgs, ...}: {
    home.packages = with pkgs; [
      (aseprite.override {
        # Skia m124 使用了 Clang 23 已移除的 __builtin_ia32_vcvtph2ps256。
        skia-aseprite = skia-aseprite.override {
          clangStdenv = llvmPackages_21.stdenv;
        };
      })
    ];
  };
}
