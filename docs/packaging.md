# 打包指南

## 新增或更新自打包软件

在上游的 `pkgs/` 中维护包定义，并在 `default.nix` 中用 `pkgs.callPackage` 导出。如果一个包依赖另一个自打包的软件，在 `default.nix` 中把依赖作为参数传入。`rime-data-tiger` 和 `huma-rime` 使用这种方式。[qianlitt/nur-packages](https://github.com/qianlitt/nur-packages)

上游合并变更后，在本仓库运行 `nix flake update nur-qianlitt` 更新锁定版本。可用 `nix build github:qianlitt/nur-packages#包名` 直接构建上游软件包。

## 在配置中使用

`nur-qianlitt` 的 `nixpkgs` 跟随本仓库。按目标平台选取上游的包，例如在 NixOS 模块中获取 `aria-conf`。

```nix
inputs.nur-qianlitt.packages.${pkgs.stdenv.hostPlatform.system}.aria-conf
```

完整用法见 [Aria2 模块](../modules/services/downloader/aria.nix)。
