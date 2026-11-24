{
  flake.modules.homeManager.mpv = {pkgs, ...}: {
    programs.mpv = {
      enable = true;

      scripts = with pkgs.mpvScripts; [
        uosc
        thumbfast
        autoload
        mpv-cheatsheet-ng
        mpris
        sponsorblock
        mpv-notify-send
        reload
      ];
    };

    home.packages = with pkgs; [
      yt-dlp
    ];
  };
}
