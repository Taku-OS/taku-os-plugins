# Elements 工作区桥接插件

将 [`kvnloo/elements`](https://github.com/kvnloo/elements) 移动端工作区（`com.t3tools.t3code.z0live` / `com.t3tools.t3code`）接入 Taku OS。

## 功能

- `sh scripts/elements.sh --action detect`：检测已安装的 Elements Android 包名。
- `sh scripts/elements.sh --action open --display 4 --route settings/orb`：在指定的后台显示屏打开 Elements（默认拒绝 Display 0，避免抢占用户焦点）。
- `sh scripts/elements.sh --action sync-orb --orb jarvis-orb --theme glass --size 168 --follow-app-theme true`：将 Elements 的 Orbitals 悬浮球配置同步到 `app.zer0.z0live`。

## 权限与验证边界

- 仅声明 `android-shell`，无网络访问。
- 验证范围：主机自动化校验与单元测试通过；Taku Pixel 9 真机验收待完成。
