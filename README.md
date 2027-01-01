<h1 align="center">:snowflake: NixOS Config :snowflake:</h1>

<p align="center">
  <a href="flake.nix"><img alt="NixOS unstable" src="https://img.shields.io/badge/NixOS-unstable-89b4fa?style=for-the-badge&amp;logo=nixos&amp;logoColor=cdd6f4&amp;labelColor=313244"></a>
  <a href="modules/framework/home-manager.nix"><img alt="Home Manager" src="https://img.shields.io/badge/Home-Manager-f5c2e7?style=for-the-badge&amp;logo=nixos&amp;logoColor=cdd6f4&amp;labelColor=313244"></a>
</p>

<p align="center">
  <a href="docs/architecture.md">配置架构</a> ·
  <a href="docs/sops.md">密钥管理</a> ·
  <a href="docs/packaging.md">打包指南</a> ·
  <a href="docs/write-overlays.md">Overlay 编写指南</a>
</p>

## 桌面与终端

| 组件         | 配置                                                                                                                                                                                           |
| ------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 登录管理器   | [Ly](modules/programs/desktop/display-manager.nix)                                                                                                                                             |
| Wayland 桌面 | [Hyprland](modules/programs/desktop/window-manager/hyprland/) + [Noctalia](modules/programs/desktop/quickshell/noctalia/)                                                                      |
| 主题         | [Stylix](modules/programs/desktop/stylix.nix) · Catppuccin Mocha                                                                                                                               |
| 中文输入法   | [Fcitx5 + Rime](modules/programs/desktop/fcitx5.nix)                                                                                                                                           |
| 终端         | [Kitty](modules/programs/desktop/kitty.nix) + [Zellij](modules/programs/cli/zellij/)                                                                                                           |
| Shell        | [Fish](modules/programs/cli/fish/) + [Starship](modules/programs/cli/starship.nix)                                                                                                             |
| 编辑器       | [Nixvim](modules/programs/cli/nixvim/)、[VS Code](modules/programs/desktop/editor/vscode.nix)                                                                                                  |
| 文件管理器   | [Yazi](modules/programs/cli/yazi/)、[Luciole](modules/programs/desktop/filemanager/luciole.nix)                                                                                                |
| 浏览器       | [Zen Browser](modules/programs/desktop/browser/zen/)、[Chromium](modules/programs/desktop/browser/chromium.nix)                                                                                |
| 笔记与阅读   | [Obsidian](modules/programs/desktop/obsidian.nix)、[Anki](modules/programs/desktop/anki.nix)、[Calibre](modules/programs/desktop/calibre.nix)、[Zathura](modules/programs/desktop/zathura.nix) |
| 影音与创作   | [mpv](modules/programs/desktop/mpv.nix)、[Aseprite](modules/programs/desktop/aseprite.nix)、[Godot](modules/programs/desktop/godot.nix)                                                        |
| 透明代理     | [Honk](modules/hosts/desktop-rin/services/dae.nix)                                                                                                                                             |

[系统](modules/system/)、[应用](modules/programs/)和[服务](modules/services/)按模块组织，由[各主机](modules/hosts/)按需导入。

## 构建与切换

> [!IMPORTANT]
> 在其他机器上复用时，请从[主机模板](modules/hosts/_template/)开始，调整硬件、磁盘和网络配置，并配置好 [SOPS 密钥](docs/sops.md)。

以下命令以 `rin` 为例，需启用 `nix-command` 和 `flakes`，并在仓库根目录运行。

```bash
# 仅构建
nix build .#nixosConfigurations.rin.config.system.build.toplevel

# 在 rin 上切换系统，同时更新 Home Manager
sudo nixos-rebuild switch --flake .#rin
```

## 开发与检查

```bash
nix develop
nix fmt -- .
nix flake check --show-trace
```

新增 Nix 文件后先用 `git add` 加入索引。

修改 `flake-file.inputs` 后，运行 `nix run .#write-flake` 重新生成 [`flake.nix`](flake.nix)。

## 参考

- [ryan4yin/nix-config](https://github.com/ryan4yin/nix-config)
