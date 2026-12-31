# dae

## 节点与订阅

每个值只写对应配置块的内容，不含外层大括号。下面是示例：

```yaml
services:
  dae:
    node: |
      example: 'socks5://127.0.0.1:1080'
    subscription: |
      sub: 'https://example.org/sub'
```

在 [rin 的 dae 配置](../../modules/hosts/desktop-rin/services/dae.nix) 中，`secretSections` 当前为 `["subscription"]`。可选值还有 `["node"]` 和 `["node" "subscription"]`。只列出密文中已有的键。删除密钥前，先从列表中移除对应项。

sops-nix 在运行时依次合并 [公共配置](../../modules/services/dae/common.dae)、[dae 分组配置](../../modules/services/dae/dae.dae) 和所选的密钥块，生成仅 root 可读的 `/run/secrets/rendered/config.dae`。模板变化后，sops-nix 会重启 `dae.service`。密钥管理方式见 [SOPS 文档](../sops.md)。

**将 `secretSections` 设为 `[]` 只会停用密钥注入。**此时 dae 直接使用公共配置和分组配置，仍按原有 DNS 和路由规则分流，未匹配流量仍走 `Proxy`。如果没有可用节点，需要代理的请求可能失败。
