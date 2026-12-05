{inputs, ...}: {
  flake.modules.homeManager = {
    "compress.min" = {pkgs, ...}: {
      home.packages = with pkgs; [
        ouch
      ];
    };
    "compress.full" = {pkgs, ...}: {
      imports = [
        inputs.self.lib.modules.homeManager."compress.min"
      ];

      home.packages = with pkgs; [
        _7zip-zstd-rar
        unrar
        unzip
        gzip
        bzip2
        xz
        zstd
      ];
    };
  };
}
