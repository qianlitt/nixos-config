{
  perSystem = {pkgs, ...}: {
    packages.creamlinux = import (pkgs.fetchFromGitHub {
      owner = "Novattz";
      repo = "creamlinux-installer";
      tag = "v1.8.0";
      hash = "sha256-78NexMKBlJltCGb1qDK4B2kYNMdVAWNxgSUDnNjOJhM=";
    }) {inherit pkgs;};
  };
}
