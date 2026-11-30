# 蘇清的 Project Iron 简体中文补丁 / SuQing's Project Iron Chinese Patch

**1.0.2-rc.1 · 2026-11-30**

补齐 Project Iron 0.7.0 白色器械翻译 适用范围与依赖按本版 mod.info。游戏内验收按各项记录。

Chinese strings for the white equipment in Project Iron 0.7.0 See the current mod.info for prerequisites and supported builds. Gameplay checks are tracked per feature.


## Project Iron 0.7.0 适配 / Compatibility

`1.0.2-rc.1` 支持 B42.21–42.22 单人。补齐 Project Iron 0.7.0 的 16 条白色器械相关译文，覆盖菜单、物品和家具名。B42.22.2 原生翻译读取已通过，游戏内待验。

`1.0.2-rc.1` targets B42.21–42.22 single-player. It adds 16 Chinese translations for white equipment menus, inventory items, and moveables in Project Iron 0.7.0. The B42.22.2 native translator check passed. In-game testing is pending.

[返回总目录 / Back to index](../../README.md) · [English overview](../../README.en.md)

| 项目 / Field | 当前值 / Current value |
| --- | --- |
| Mod ID | `SuQingProjectIronCN_4221` |
| 补丁版本 / Patch version | `1.0.2-rc.1` |
| 适用 / Target | Project Zomboid Builds 42.21–42.22 |
| 必需前置 / Required mod | Project Iron: One Last Rep 0.6.0 / 0.7.0, `SweatWorkz` |
| 加载在其后 / Load after | `SweatWorkz`, `B42ModTrans_CN`, `GardeniaTranslate_CN` |

## 中文说明

为 Project Iron 0.6.0 和 0.7.0 提供简体中文资源，覆盖 24 个沙盒选项、右键菜单、器械与训练动作、家具状态、补剂和流体、提示、状态图标及音效选项。补丁通过原生语言资源加载，游戏选择简体中文后使用。两项通用汉化只有在已启用时才参与加载排序。

0.7.0 的 204 个上游英语资源键均有对应译文，既有的右键菜单、家具状态和音效补译也已保留。补丁名和描述通过 `Translate/CN/Mod.json` 本地化。数据资源沿用原来的物品、家具和音效 ID，训练、经验、补剂计时和存档数据由 Project Iron 处理。

调试或管理员领取器械菜单的个别名称使用了通用文本查询，器械生成失败的角色发言由上游 Lua 写死，这些分支可能保留英文。离线检查覆盖 UTF-8、JSON、全部上游键和占位符，并将补齐的键与安装包中的实际调用对照。建议在简体中文的 B42.21–42.22 单人环境重启后，检查沙盒页、器械右键、补剂提示和状态图标的显示。

## English notes

This patch supplies Simplified Chinese resources for Project Iron 0.6.0 and 0.7.0. It covers the 24 sandbox settings, context menus, equipment and exercises, moveable states, supplements and fluids, tooltips, status icons, and sound options. Select Simplified Chinese in the game. The two general translation packs affect load order when enabled.

The patch covers all 204 upstream English keys in 0.7.0 and keeps the existing translations for additional menu, moveable-state, and sound labels. The native `Translate/CN/Mod.json` file localizes the patch name and description. Project Iron continues to own exercise mechanics, XP, supplement durations, and saved data.

Some equipment labels in the debug and admin grant menu use generic lookup, and the failure speech there is written directly in upstream Lua. Those branches can retain English. Offline checks cover UTF-8, JSON, all upstream keys and placeholders, and the upstream references for the added keys. In-game acceptance is pending. After restarting a B42.21–42.22 Simplified Chinese single-player session, check the sandbox page, equipment menus, supplement tooltips, and status icons.

## 来源 / Source

译文按本机 Project Iron 0.6.0 和 0.7.0 的资源与实际调用独立编写。 / The translations were authored against the installed Project Iron 0.6.0 and 0.7.0 resources and their call sites.

[Project Iron: One Last Rep · Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3830338118)
