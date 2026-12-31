{lib, ...}: {
  # 相对于项目根目录解析路径。
  flake.factory.root = lib.path.append ../../.;
}
