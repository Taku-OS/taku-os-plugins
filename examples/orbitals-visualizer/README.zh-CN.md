# Orbitals 可视化插件

将 [`@kvnloo/orbitals`](https://github.com/kvnloo/orbitals)（AODL 编排元素与语音悬浮球）接入 Taku OS。

## 功能

- `sh scripts/orbitals.sh --action catalog`：输出支持的球体引擎、主题与 AODL 拓扑元素列表。
- `sh scripts/orbitals.sh --action blackboard --topology parallel --epoch 2 --lanes "fast-1:thinking,large-1:answered"`：生成确定性的 Orbitals Blackboard JSON 与拓扑元素（未知拓扑默认降级为 `unknown`）。
- `sh scripts/orbitals.sh --action push-orb --orb jarvis-orb --theme jarvis --size 168`：向悬浮球宿主广播经过白名单校验的配置（`z0live.action.SET_ORB_CONFIG`）。

## 权限与验证边界

- 仅声明 `android-shell`，无网络访问。
- 验证范围：主机自动化校验与单元测试通过；Taku Pixel 9 真机验收待完成。
