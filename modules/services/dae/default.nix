{inputs, ...}: {
  flake.modules.nixos."services.dae" = {
    lib,
    pkgs,
    ...
  }: let
    # clang 23 生成的进程名索引无法通过 eBPF 校验，见 dae#1172。
    dae = inputs.daeuniverse.packages.${pkgs.stdenv.hostPlatform.system}.dae-unstable.override {
      clang = pkgs.llvmPackages_21.clang;
    };
    btfPatch = pkgs.fetchurl {
      url = "https://github.com/cilium/ebpf/commit/f09cbc10405f1c3f86ed50e29830f0c6dbd9bf9e.patch";
      hash = "sha256-2tTCi8ZtghJaAZUBccV2Cs2KCxOug17+MfiUehr7AQs=";
    };
  in {
    imports = [inputs.daeuniverse.nixosModules.dae];

    services.dae = {
      enable = true;
      # Linux 7.4 的 *.extra 是 BTF 附加数据。上游更新 cilium/ebpf 后移除此补丁。
      package = dae.overrideAttrs (old: {
        postConfigure =
          (old.postConfigure or "")
          + ''
            go mod download github.com/cilium/ebpf
            dir=$(go list -m -f '{{.Dir}}' github.com/cilium/ebpf)
            chmod u+w "$dir/btf" "$dir/btf/kernel.go"
            patch -d "$dir" -p1 < ${btfPatch}
          '';
      });
      openFirewall.enable = lib.mkDefault false;
      assetsPath = "/var/lib/geodata/current";
      config = ''
        global {
          wan_interface: auto
          disable_waiting_network: true
        }
        routing {
          # 纯直连阶段让系统直接查询 DNS，避免 dae 接管 53 端口。
          dport(53) -> must_direct
          fallback: direct
        }
      '';
    };
  };
}
