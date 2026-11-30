# 蘇清的针剂减重与肾上腺素笔兼容补丁 / SuQing’s Stim Weight and Adrenapen Compatibility Patch

[返回总目录 / Back to index](../../README.md) · [English overview](../../README.en.md)

| 项目 / Field | 当前值 / Current value |
| --- | --- |
| Mod ID | `Codex_StimCompatibility_4221` |
| 文件夹 / Folder | `Codex_StimCompatibility_4221` |
| 版本 / Version | `1.0.4` |
| 适用 / Target | Build 42.21–42.22 单人 / single-player. Tested offline on 42.22.2. |
| 元数据硬依赖 / Declared prerequisites | `TarkovCombatStims`, `AdrenalineShot` |
| 原样require / Literal require | `TarkovCombatStims,AdrenalineShot` |
| 加载在其后 / Load after | `TarkovCombatStims`, `AdrenalineShot`, `Codex_SuQingWearableCompat_4221` |

## 中文说明

13种成品CombatStims针剂及Adrenapen默认重量0.01、空针筒0.01，并增加针剂盒兼容、肾上腺素笔汉化及240游戏分钟药效。保留已有自定义重量和过量机制；这是含玩法调整的补丁。

只按需要安装本子补丁，不能把本仓库30项当作所有主模组的共同前置。`loadModAfter`是加载顺序声明，不等于要求安装列出的全部模组。`require`原字节保留，包括历史前缀语法；本仓库不擅自迁移Mod ID或改变依赖。

本补丁运行文件共20份。仓库直接收录15份自制桥接/翻译/元数据，另从本机上游原件复制重建4份、应用上下文差异重建1份。完整路径、输入与输出SHA-256见[重建清单](../../rebuild-manifest.json)。第三方完整美术、原始覆盖文件和针剂reference原件不直接入Git。

使用`tools/rebuild.py --mod-id "Codex_StimCompatibility_4221" --check`配合所需来源根参数，先验证来源；再使用全新的隔离`--output`目录。缺失文件、上游更新或SHA不符会拒绝输出，不能靠重命名新版本绕过。工具不下载、不订阅、不部署、不编辑当前启用列表。原始个人README/backup/.bak不作为运行源码发布，内容已在本页重新整理。

## English notes

Sets default weight of 13 finished CombatStims injectors and Adrenapen to 0.01 and empty syringes to 0.01, adds case compatibility/localization and a 240-game-minute adrenaline duration. Existing custom weights and overdose rules stay. This includes gameplay changes.

Install this optional subpatch only for the relevant use case. All 30 are not a universal prerequisite. `loadModAfter` declares ordering, not a requirement to install every named mod. Literal `require` bytes, including historical prefix syntax, remain unchanged. No IDs or dependencies are migrated.

There are 20 runtime files: 15 tracked bridge/translation/metadata files, 4 local upstream copies and 1 context-diff reconstructions. The [manifest](../../rebuild-manifest.json) records every input/output SHA-256 and path. Full third-party artwork, overlay originals and stimulant reference originals are not stored in Git.

Run `tools/rebuild.py --mod-id "Codex_StimCompatibility_4221" --check` with the required source-root arguments, then use a new isolated `--output` directory. Missing or updated sources fail their pinned hashes; do not substitute a renamed newer file. The tool performs no download, subscription, deployment or enabled-list edits. Old personal README/backup/.bak artifacts are not shipped as runtime source; current guidance is collected here.

## 验证边界 / Validation boundary

用当前两项原作和原厂 Kahlua 核对 15 个重量目标、针剂盒入口、肾上腺素笔的延迟及 240 游戏分钟药效、过量规则和源文件回退。

Checked the 15 weight targets, injector-case paths, adrenaline delay and 240-game-minute effect, overdose behavior and source fallback against both installed upstream mods on stock Kahlua.

重建SHA一致仅证明还原了审计时的运行文件，不等于游戏内、所有组合、多人或存档持久化验收。原有调试、测试版或单人限制仍以该补丁为准。先在隔离单人档按本功能操作检查，勿把正式档当作自动测试环境。

Exact reconstruction proves byte identity to the audited local runtime files, not gameplay, all combinations, multiplayer or persistence. Existing test/single-player restrictions remain. Use an isolated single-player test save for acceptance; this repository never opens a personal save.

## 来源与权利 / Sources and rights

见[第三方来源说明](../THIRD_PARTY.md)。本仓库不对上游代码、模型、纹理或差异中的上游上下文另授MIT等许可。读取本机来源不等于获得再次分发原件的许可。

See [third-party notes](../THIRD_PARTY.md). No MIT or other blanket license is applied to upstream code, models, textures or upstream context in diffs. Access to a local source does not grant redistribution rights.
