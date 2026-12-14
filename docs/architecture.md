# NixOS Flake 配置架构

仓库采用 dendritic 结构。各功能文件向 flake 注册模块、工厂函数或其他输出，主机和用户配置通过模块名组合所需功能。

## 1. Flake 入口与输出

```mermaid
flowchart TB
    Declarations["modules/ 中的 flake-file.inputs 和入口定义"]
    Entry["生成的 flake.nix"]
    Tree["import-tree ./modules"]
    Parts["flake-parts.lib.mkFlake"]
    Registry["flake.modules<br/>nixos / homeManager / darwin / generic"]
    Keyed["flake.lib.modules<br/>带稳定 key 的导入入口"]
    Factory["flake.factory<br/>按参数生成模块"]
    Targets["hosts 和 users 下的 flake-parts.nix"]
    Builders["flake.lib<br/>mkNixos / mkHomeManager"]
    Configs["nixosConfigurations.rin / frieren<br/>homeConfigurations.elaina"]
    Tooling["perSystem<br/>devShells / formatter / checks"]
    Overlays["overlays"]

    Declarations -.->|nix run .#write-flake| Entry
    Entry --> Tree
    Entry -->|传入 inputs| Parts
    Tree -->|加载 flake-parts 模块| Parts
    Parts --> Registry
    Registry --> Keyed
    Parts --> Factory
    Parts --> Targets
    Parts --> Tooling
    Parts --> Overlays
    Targets -->|调用| Builders
    Keyed -->|提供主机或用户模块| Builders
    Builders --> Configs
```

[入口定义](../modules/framework/flake-file.nix) 和各模块里的 `flake-file.inputs` 是 [flake.nix](../flake.nix) 的生成来源。修改依赖声明后需运行 `nix run .#write-flake`。日常求值时，根入口将 `inputs` 和 `import-tree ./modules` 的结果交给 flake-parts。

- `flake.modules.<class>.<name>` 是原始模块注册表。同一 class 和名称下的定义会合并，因此一台主机的硬件、服务和用户可以分散在多个文件中。
- `flake.lib.modules.<class>.<name>` 由 [keyedModules.nix](../modules/lib/keyedModules.nix) 从注册表派生。每个包装模块以 `flake.modules.<class>.<name>` 为稳定的 `key`，供 Nix 模块系统在多条导入路径中去重。仓库内引用已注册模块时使用 `self.lib.modules` 或 `inputs.self.lib.modules`。
- `flake.factory` 存放参数化函数，由调用方把返回的模块加进 `imports`，或合并进 `flake.modules`。例如主机用 `factory.i18n` 选择语言，公共用户定义用 `factory.user` 生成账户和 Home Manager 接入模块。
- `perSystem` 按平台导出开发环境、格式化器和检查。自打包的软件由 `nur-qianlitt` 输入提供。Overlay 通过 `flake.overlays` 暴露，例如 Fcitx5 overlay 从该输入获取同平台的 `rime-data-tiger`。参见[打包指南](packaging.md)。
- Darwin 有模块注册和 `mkDarwin` 辅助函数，当前 flake 没有 `nix-darwin` 输入或 `darwinConfigurations` 目标。

## 2. NixOS 配置如何组装

1. 主机目录下的 `config.nix`、`hardware.nix`、`disk.nix`、`network.nix`、`services/` 和 `users/` 各自向 `flake.modules.nixos.<hostname>` 提供定义。主机模块通过 `imports` 组合 profile、功能模块和参数化模块，再补充本机设置。
2. 同目录的 `flake-parts.nix` 调用 [`mkNixos system name`](../modules/lib/mkConfiguration.nix)。它将带稳定 `key` 的 `self.lib.modules.nixos.<hostname>` 和一个提供默认 `nixpkgs.hostPlatform`、`networking.hostName` 的模块交给 `nixpkgs.lib.nixosSystem`，将求值入口导出为 `nixosConfigurations.<hostname>`。
3. `sudo nixos-rebuild switch --flake .` 默认按当前主机名选择配置，构建 `nixosConfigurations.<hostname>.config.system.build.toplevel` 并激活该系统。

```mermaid
flowchart TB
    HostFiles["主机配置文件<br/>硬件、磁盘、网络、服务、用户"]
    Registry["flake.modules.nixos.&lt;hostname&gt;"]
    Host["self.lib.modules.nixos.&lt;hostname&gt;"]
    Target["主机目录下的 flake-parts.nix"]
    Builder["mkNixos system name"]
    Defaults["默认平台与主机名"]
    Eval["nixpkgs.lib.nixosSystem"]
    Result["nixosConfigurations.&lt;hostname&gt;"]
    Build["config.system.build.toplevel"]
    Switch["nixos-rebuild switch"]
    Integration["内嵌 Home Manager 模块"]
    User["共享用户模块与主机用户设置"]
    Home["config.home-manager.users.&lt;user&gt;"]

    HostFiles -->|合并定义| Registry
    Registry -->|加上稳定 key| Host
    Host -->|传入 modules| Eval
    Host -->|经 profile-default 导入| Integration
    Integration -->|提供 NixOS 选项| Home
    User -->|合并到| Home
    Home -->|纳入系统求值| Eval
    Target -->|调用| Builder
    Builder --> Eval
    Defaults -->|传入 modules| Eval
    Eval --> Result
    Result --> Build
    Switch -->|选择、构建并激活| Build
```

用户环境通过同一次 NixOS 模块求值纳入系统。`nixos.profile-default` 导入 [`nixos.home-manager`](../modules/framework/home-manager.nix)，从而加载 Home Manager 的 NixOS 模块。[用户工厂](../modules/lib/mkUser.nix) 创建系统账户，并将 `self.lib.modules.homeManager.<user>` 接到 `home-manager.users.<user>.imports`。主机可继续向该用户追加设置，合并结果位于 `nixosConfigurations.<hostname>.config.home-manager`。

`homeConfigurations.<user>` 由 `mkHomeManager` 单独导出，也读取共享用户模块。NixOS 组装路径没有引用这个独立输出，因此它不参与 `nixos-rebuild switch --flake .` 的系统构建。
