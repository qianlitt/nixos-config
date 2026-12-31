# 配置 dae 或 Honk

本指南用于在 NixOS 上为本机启用透明代理。公共配置自动选择 WAN 接口，不接管其他设备的流量。先用直连模式验证服务和 DNS，再按需接入节点或订阅。

## 1. 选择核心并启用直连

在 `modules/hosts/<主机目录>/services/dae.nix` 中添加以下配置。将 `<host>` 替换为目标主机注册的 NixOS 模块名。新建文件后用 `git add` 将它加入索引，确保 flake 能读取它。

```nix
{inputs, ...}: {
  flake.modules.nixos."<host>" = {...}: let
    service = "honk"; # dae 或 honk
  in {
    imports =
      with inputs.self.lib.modules;
      with inputs.self.factory; [
        nixos."services.${service}"

        (geodataUpdater {
          inherit service;
          source = "loyalsoldier";
          required = true;
        })
      ];
  };
}
```

只导入一个核心。示例使用 Honk，改成 `service = "dae";` 即可切换。两者的通用模块都可以独立于 SOPS 运行。

| `service` | NixOS 选项            | systemd 单元   | SOPS 键前缀      |
| --------- | --------------------- | -------------- | ---------------- |
| `"honk"`  | `services.honk-proxy` | `honk.service` | `services/honk/` |
| `"dae"`   | `services.dae`        | `dae.service`  | `services/dae/`  |

按下方[应用与排障](#应用与排障)中的命令检查服务和域名解析。只需要直连时，保留以上配置即可。

## 2. 准备节点或订阅

按 [SOPS 文档](../sops.md) 配置目标主机的解密密钥和 sops-nix，编辑密钥仓库中的 `hosts/<host>.yaml`。根据核心和所需的配置块选择密钥。下表中的 `secretSections` 是下一步主机配置里的变量。

| `secretSections`          | 行为                                                |
| ------------------------- | --------------------------------------------------- |
| `["subscription"]`        | 读取订阅，启用分组和路由                            |
| `["node"]`                | 读取静态节点，启用分组和路由                        |
| `["node" "subscription"]` | 同时读取两者，启用分组和路由                        |
| `[]`                      | 跳过代理密钥和模板，保留公共 DNS 分流，流量默认直连 |

**没有节点时请显式设为 `[]`。** 订阅下载失败或节点全部不可用时，服务不会自动切换到直连模式。切换核心前，确认目标核心下已有所选密钥，或先用 `[]` 验证直连。

每个值只写对应块的内容，外层大括号由模板生成。下面的地址仅作格式示例，按需保留对应键。

```yaml
services:
  honk:
    node: |
      example: 'socks5://127.0.0.1:1080'
    subscription: |
      sub: {
          url: 'https://example.org/sub'
          route: direct
      }
  dae:
    node: |
      example: 'socks5://127.0.0.1:1080'
    subscription: |
      sub: 'https://example.org/sub'
```

Honk 示例中的 `route: direct` 让订阅请求直连，适合首次启动时无需代理即可访问的订阅地址。删除密钥前先从 `secretSections` 中移除对应项。不要把真实订阅地址或节点凭据写入仓库中的 `.dae` 文件。

## 3. 在主机配置中接入 SOPS

用下面的完整示例替换第一步的配置。保留之前选择的 `service` 和 `source`，将 `<host>` 替换为主机模块名和对应的密钥文件名。确认所选密钥已包含在 flake 的 `secrets` 输入中，再将 `secretSections` 改为需要的列表，例如 `["subscription"]`。

```nix
{inputs, ...}: {
  flake.modules.nixos."<host>" = {
    config,
    lib,
    ...
  }: let
    service = "honk"; # dae 或 honk
    option =
      if service == "honk"
      then "honk-proxy"
      else "dae";

    read = file: builtins.readFile (inputs.self.factory.root "modules/services/dae/config/${file}.dae");

    # 按 hosts/<host>.yaml 中已有的密钥选择 "node" 和/或 "subscription"。
    secretSections = [];
    key = section: "services/${service}/${section}";
  in {
    imports =
      with inputs.self.lib.modules;
      with inputs.self.factory; [
        nixos."services.${service}"

        (geodataUpdater {
          inherit service;
          source = "loyalsoldier";
          required = true;
        })
      ];

    config = lib.mkIf (secretSections != []) {
      sops.secrets = lib.genAttrs (map key secretSections) (_: {
        sopsFile = "${inputs.self.inputs.secrets}/hosts/<host>.yaml";
      });
      sops.templates."config.dae" = {
        content = lib.mkMerge [
          (lib.mkBefore (read "common"))
          (read service)

          (lib.mkAfter (
            lib.concatMapStringsSep "\n" (section: ''
              ${section} {
                ${config.sops.placeholder.${key section}}
              }
            '')
            secretSections
          ))

          (lib.mkOrder 2000 (read "routing"))
        ];
        restartUnits = ["${service}.service"];
      };

      services.${option}.configFile = config.sops.templates."config.dae".path;
      systemd.services.${service}.after = ["sops-install-secrets.service"];
    };
  };
}
```

重新应用配置并检查服务日志。切换核心时，节点和订阅都会从新核心对应的键前缀读取。

## 配置如何生效

启用密钥时，sops-nix 在运行时渲染 `/run/secrets/rendered/config.dae`，通过 `configFile` 交给所选核心。模板变化时 sops-nix 重启对应服务。修改配置时按以下顺序找到源文件，直接编辑运行时文件的改动会被覆盖。

1. [common.dae](../../modules/services/dae/config/common.dae) 定义全局参数和 DNS。国内域名及微软、苹果的中国区域名使用阿里 DoH，其余使用 Cloudflare DoH。优先 IPv4，拒绝 HTTPS 和 SVCB 类型的 DNS 查询。
2. [honk.dae](../../modules/services/dae/config/honk.dae) 或 [dae.dae](../../modules/services/dae/config/dae.dae) 定义核心专属配置。Honk 使用 `score` 策略，AI、Netflix 和 Wallet 按名称筛选美国节点，后备组为 `Proxy`。
3. 按 `secretSections` 的列表顺序插入密钥块。
4. [routing.dae](../../modules/services/dae/config/routing.dae) 定义分流顺序。组播、私网和大部分中国大陆 IP 提前直连，随后拦截 853 端口和 UDP 443，再按服务分组。未匹配的流量走 `Proxy`。

直连模式使用各模块的 `config`，不加载代理分组或上述路由文件。[Honk 模块](../../modules/services/dae/honk.nix) 仍会读取 `honk.dae` 中 `# Proxy groups` 之前的状态与缓存设置。**保留这行分隔注释**，新增代理分组时放在它之后。[dae 模块](../../modules/services/dae/dae.nix) 只使用公共配置和直连路由。

Honk 的工作目录和数据目录均为 `/var/lib/honk-official`，权限为 `0700`。这里保存订阅和缓存状态，不持久化 DNS 缓存。当前官方版本无法读取旧完整版创建的较新数据库，因此单独使用此目录。

## Geo 数据

公共 DNS 规则依赖 GeoSite，直连模式也需要 Geo 数据。[geodataUpdater](../../modules/services/dae/geo.nix) 的 `source` 参数可选 `loyalsoldier` 或 `metacubex`。

- 启动前，`geodata-init.service` 检查 `/var/lib/geodata/current` 中的 `geosite.dat` 和 `geoip.dat`。两个文件都非空时跳过下载。首次初始化失败会阻止核心启动。
- `geodata-update.timer` 每天触发，随机延迟最多 30 分钟。[更新脚本](../../modules/services/dae/geodata-update.sh) 先下载同一发布源的 SHA-256 校验文件，只下载缺失或内容变化的数据。校验通过后原子替换目录，并重载正在运行的核心。
- 切换数据源后可手动触发更新，因为初始化会复用已有文件。

```bash
sudo systemctl start geodata-update.service
journalctl -u geodata-update.service -b --no-pager
```

## 应用与排障

在目标主机的仓库根目录执行以下命令。将 `<host>` 替换为 flake 中的 NixOS 配置名。使用 dae 时将命令中的 `honk.service` 换成 `dae.service`。

```bash
sudo nixos-rebuild switch --flake ".#<host>"
systemctl status honk.service --no-pager -l
journalctl -b -u honk.service -u geodata-init.service -n 100 --no-pager -l
getent ahostsv4 www.baidu.com
getent ahostsv4 github.com
```

| 现象                             | 排查步骤                                                                                                                                                          |
| -------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Honk 未启动                      | 先检查 Geo 初始化和 SOPS 密钥路径，再看 Honk 首条错误。若出现 eBPF verifier 拒绝加载 `wan_egress_l2`，检查 Honk 模块中的 Linux 7.4 兼容补丁是否仍适用于当前版本。 |
| 订阅刷新失败                     | 检查订阅地址、域名解析和订阅下载路由。日志中的 `keeping active nodes` 表示保留现有节点，不能据此确认刷新成功。                                                    |
| 远端 DNS 返回 `SERVFAIL`         | 查看完整的 `DNS dial route` 错误，检查代理组是否有可用节点。可临时切换到 `[]` 对比，直连模式仍需能访问远端 DoH。                                                  |
| GeoSite 规则提示 `zero matchers` | 核对当前数据源中的分类和属性。例如现有 Go 规则使用 `geosite: golang`，与 `geosite: category-dev@golang` 含义不同。                                                |

分享日志前遮盖订阅地址和凭据，不要贴出完整的渲染配置。
