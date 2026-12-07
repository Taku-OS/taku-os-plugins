# z0live 语音助手插件

将独立的 `app.zer0.z0live` 常驻悬浮球语音助手接入 Taku OS。

## 功能

一次输入，返回一行 JSON：

- `sh scripts/z0live.sh --action status`：检查 `app.zer0.z0live` 是否已安装以及是否持有 `android.app.role.ASSISTANT`。
- `sh scripts/z0live.sh --action start|mute|end`：发送公开的 `z0live.action.START` / `MUTE` / `END` 协议。
- `sh scripts/z0live.sh --action set-orb --orb jarvis-orb --theme jarvis --size 168`：通过 `z0live.action.SET_ORB_CONFIG` 更新悬浮 Orbitals 球体样式（严格白名单校验）。
- `sh scripts/z0live.sh --action open-picker` / `--action set-default --package <pkg>`：打开默认数字助手选择器或切换 `ROLE_ASSISTANT`。

## 权限与验证边界

- 仅声明 `android-shell`，不访问网络或凭证。
- 验证范围：主机自动化验证（`validate.py`、`test-package.py` 与 `--dry-run` / mock 测试）；Taku Pixel 9 真机验收待完成。
