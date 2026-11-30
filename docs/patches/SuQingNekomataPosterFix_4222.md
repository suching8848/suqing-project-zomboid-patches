# 蘇清的猫又岭挂画搬运修复 / Nekomata Ridge Poster Pickup Fix

**0.1.0 · 2026-11-30**

蘇清的猫又岭挂画搬运修复 / Nekomata Ridge Poster Pickup Fix 适用范围与依赖按本版 mod.info。游戏内验收按各项记录。

修复猫又岭指定挂画的拼接、墙面朝向与转角柱搬运。适用 B42.22.2 单人。 <LINE> Repairs poster grids, wall orientations and the exhibition poster's pillar attachment in Nekomata Ridge. Single-player Build 42.22.2. See the current mod.info for prerequisites and supported builds. Gameplay checks are tracked per feature.


## 简体中文

`SuQingNekomataPosterFix_4222` 0.1.0，适用《僵尸毁灭工程》B42.22.2 单人模式。必需前置为 `Nekomata Ridge`（工坊 3782173659）及其原有依赖。加载顺序在猫又岭之后。此版本为候选版，已完成离线回归，进档验收待完成。

- **展会海报 · 角色 01**。三楼（Z=2）从 `(12680,8650)` 延伸到 `(12680,8654)`。选家具搬运，用 R 切到海报。五格共用一组，原版会把五个带编号的部件放在原画各格地面。收齐 1/5 至 5/5，到连续五格、沿 Y 排列的空西墙上安放，画面朝东。中途缺件时可保留已有部件。
- **游牧民挂画 A、B**。二楼（Z=1），A 在 `(13014,8544–8545)`，B 在 `(13003,8543–8544)`。两幅各有独立的左右半幅，每半幅单独拾取和挂回，各重 0.5。沿同一面西墙相邻摆放，右半幅在较小的 Y。已经带走的 `Painting236 (1/1)` 仍对应 A 的右半幅。
- 另修复展会角色 03、BA02 的拼接方向，补齐三联画、02、05 和 06 至 09 号挂画的墙饰搬运属性。三联画逐幅收取。详见下面的图块索引。

**图块索引**

| 游戏内对象 | 原图块 ID（共享前缀后列出后缀） |
| --- | --- |
| 展会海报 · 角色 01 | `nekoneko_haibao_nijigen_`，12、11、10、9、8，从 Y 小到大，对应 1/5 至 5/5 |
| 游牧民挂画 A 左、右 | `nekoneko_haibao_nijigen02_0`、`nekoneko_haibao_nijigen02_1` |
| 游牧民挂画 B 左、右 | `nekoneko_haibao_nijigen02_2`、`nekoneko_haibao_nijigen02_3` |
| 展会角色 03、BA02 | `nekoneko_haibao_nijigen_`，0–3、27–29 |
| 三联画、展会 02、展会 05 | 同一前缀，32–34、35–37、40–41 |
| 游牧民挂画 06 至 09 | 同一前缀，48、49、50、51 |

这些部件沿用原版搬运物品 `Moveables.Moveable`，外观由表内的 `worldSprite` 标识。图块属性补丁使用编号 8167，在作者的两个图集内只写入 28 个图块的属性差异。Lua 处理原展会海报末端与 `nekoneko_walls_55` 转角柱之间的拾取和回挂。两幅游牧民挂画兼容旧档中的独立物体，以及新地图上的贴墙画片。原始地图、贴图、房间、掉落表和僵尸设置均由原游戏和原模组提供。

**安装与回退**。正常退出后，将压缩包里的 `SuQingNekomataPosterFix_4222` 文件夹解压到个人 `Zomboid/mods` 目录，在目标存档的模组列表里启用。本补丁作为合集内的可选项提供。停用补丁后再载入会恢复原版搬运判定，已经搬走或挂回的物品位置由存档保留。需要恢复搬运前的世界状态时，使用搬运前的对应存档备份。

**维护**。原作者图块文件 `common/media/nekoneko.tiles` 的 SHA-256 为 `3d7f4eea0db5fe5ad06b1c3cfa049e8ceb2040c2aaeb8894e7420c3190eb9f78`。使用合集的 `tools/build_nekomata_poster_tile_patch.py`，以该文件为输入重建二进制差异。上游调整图块、摆位或原版搬运接口时需重新核对。原版图块加载器、搬运物品读回及 Kahlua 拾取和摆放均已离线验证。

## English

Version 0.1.0 of `SuQingNekomataPosterFix_4222` targets single-player Build 42.22.2. It requires Nekomata Ridge (Workshop 3782173659) and its existing dependencies. Load after the map. Candidate with offline verification completed. In-world acceptance is pending.

Pick up **Exhibition Poster – Character 01** on floor 3 (Z=2), along X=12680, Y=8650–8654. Use R to cycle to the poster. The native furniture action drops five numbered packages across the original tiles. Collect all five and hang them on a continuous west wall running along Y, facing east. The final tile can also attach to its original corner pillar. On floor 2 (Z=1), **Nomad Portrait A** at X=13014, Y=8544–8545 and **B** at X=13003, Y=8543–8544 each use separate halves. The right half belongs at the smaller Y. A previously held `Painting236 (1/1)` remains the right half of A.

Other repairs cover grid direction, wall attachment type and individual triptych panels. Original sprite IDs and item identities are retained. The table above lists every touched sprite. The native tile loader, item identity and single-player Lua pickup and placement paths were checked offline. This package contains a sparse tile property overlay, one client Lua file and English and Simplified Chinese moveable names.

With the game closed, extract the mod folder into the user's `Zomboid/mods` directory and enable it for the intended save. Disabling the mod restores the upstream rules on reload. Item positions already saved persist. The original Workshop files and artwork are used in place. Available as an optional module in the collection.
