# 蘇清的玩具模组液体提示修复 / SuQing's Toy Mod Fluid Tooltip Fix

[简体中文](#简体中文) · [English](#english)

## 简体中文

**1.0.2 · B42.23.0 · 单人和联机**
打开储水桶等容器并将鼠标移到液位条上时，My So-Called Toy 1.8.2、1.9.0 和 1.9.1 会对液体对象调用物品接口，导致报错。这个可选补丁让原有提示框直接处理液体，普通物品和模型套件仍使用玩具模组的处理逻辑。

- 订阅 [My So-Called Toy](https://steamcommunity.com/sharedfiles/filedetails/?id=3540268758) 和[补丁合集](https://steamcommunity.com/sharedfiles/filedetails/?id=3832223928)。启用 `SuQingToyFluidTooltip_4223` 并将其放在 `P4MySoCalledToy` 正前方。联机时由服主安排相同顺序，更新后重启。
- 1.0.2 新增原作 1.9.1 支持，保留 1.8.2 和 1.9.0。使用 `loadModBefore`，由脚本核对原作版本和来源。强制依赖会颠倒这两个模组的顺序。未启用原作或版本不匹配时，补丁不会替换绘制函数。
- 不改拼装、物品数据和存档格式，无沙盒参数。停用时只移除补丁 ID，保留原作及其他补丁。原作更新后请重新核对兼容性。
- 已在离线环境复测液位条、普通物品和模型进度。仍需在单人和联机游戏中确认实际显示。

## English

**1.0.2 · B42.23.0 · Single-player and multiplayer**
When the pointer hovers over a container's fluid bar, My So-Called Toy 1.8.2, 1.9.0 and 1.9.1 can call an inventory method on a fluid object. This optional patch passes the fluid to the existing tooltip renderer. Ordinary items and model kits still go through the toy mod.

- Subscribe to [My So-Called Toy](https://steamcommunity.com/sharedfiles/filedetails/?id=3540268758) and the [patch collection](https://steamcommunity.com/sharedfiles/filedetails/?id=3832223928). Enable `SuQingToyFluidTooltip_4223` immediately before `P4MySoCalledToy`. For multiplayer, set this order on the server and restart after updating.
- Patch 1.0.2 adds support for 1.9.1 and retains support for 1.8.2 and 1.9.0. The patch uses `loadModBefore` and verifies the version and script origins at runtime. A hard dependency would reverse the required order. With the original disabled or the version unmatched, the patch leaves the renderer alone.
- No changes to assembly, item data or save format. No sandbox settings. Disable just this patch ID to remove it. Check compatibility again when the original mod updates.
- Offline tests covered fluid bars, ordinary items and model progress. In-game display checks in both modes are pending.
