# Screen owner（屏幕归属检查）

[English](README.md) · **简体中文**

在 Agent 操作手机之前回答一个问题：我可以操作吗？该用哪个显示屏？

规则来自在真人自己的手机上运行 Agent 的经验：Agent 绝不抢占用户正在使用的屏幕。Agent 的工作放在单独的显示屏上，每次输入前先检查屏幕归谁。本插件是 Taku-OS/taku-os 中 `screen-owner` 扩展（`examples/extensions/screen-owner`）的技能形式，规则相同。

## 一个输入，一个结果

```sh
sh examples/screen-owner/scripts/check.sh --display 11 --package com.example.app
```

所有参数均可省略：`--display N`（准备使用的显示屏）、`--package PKG`（准备打开的应用）、`--person-app PKG`（用户在 0 号显示屏上正在用的应用）。结果只有一行：

```json
{"verdict":"act","displayId":11,"why":"Agent display 11 is active; display 0 stays with the person."}
```

| `verdict` | 含义 |
| --- | --- |
| `act` | 使用 `displayId` 指定的、处于活动状态的 Agent 显示屏。 |
| `wait` | 屏幕归用户。不要发送输入。 |
| `unknown` | 缺少必要信息，或请求的不是 Agent 显示屏。`why` 说明原因，不做猜测。退出码为 3。 |

规则按顺序执行：

1. 0 号显示屏归用户，请求它返回 `wait`。
2. `cmd display` 失败或没有列出 0 号显示屏，返回 `unknown`。
3. 请求的显示屏不存在，返回 `unknown`。
4. `--package` 已经在 0 号显示屏上，返回 `wait`（移动它会抢走用户的屏幕）。即使指定了 Agent 显示屏，这条检查也会执行。
5. 显式指定的 `--display` 只有等于活动的 Agent 显示屏才返回 `act`，其他显示屏（无论是否存在）都返回 `unknown`。
6. 未指定 `--display` 时，有活动的 Agent 显示屏则返回 `act`，没有则返回 `wait`。

Agent 显示屏取自 `/data/local/agentos/virtual-display/display.id`（TakuOS 的 `displays.status` 使用的文件）。只有当它大于 0 且出现在 `cmd display get-displays --ids-only` 的列表中才算活动。可用环境变量 `SCREEN_OWNER_AGENT_DISPLAY_FILE` 指定其他文件，例如测试时。

## 读取的内容

只读。运行 `cmd display get-displays --ids-only`，读取 Agent 显示屏文件；仅当给出 `--package` 而没有 `--person-app` 时，才读取 `dumpsys activity activities` 来获取 0 号显示屏最上层的应用。不发送输入、不启动应用、不改变任何显示屏。声明的权限：`authorized-adb-shell-or-on-device-shell`。不需要 root、不联网，只需要 POSIX shell。若 `dumpsys` 不可用或没有结果，则跳过应用检查，不做猜测。

## 限制

- 它不会告诉你哪个显示屏有焦点，也不知道 0 号显示屏是否亮屏。0 号显示屏按规则视为用户的，而不是实际观测到的。
- “应用已在 0 号显示屏上”只检查 0 号显示屏最上层恢复的应用。
- 结果只是一个快照，每次输入前请重新检查。
- 已在原生 Android 16 模拟器（不是 TakuOS ROM）和主机夹具上测试。未在真实的 TakuOS 手机上测试。设备安装和 Agent 调用需要另行验收。

## 许可

Kevin Rajan（[@kvnloo](https://github.com/kvnloo)）。Apache-2.0，见 LICENSE。显示屏规则由 @programmerguys 在 Taku-OS/taku-os#89 中收紧。
