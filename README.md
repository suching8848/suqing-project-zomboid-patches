# 蘇清的僵尸毁灭工程补丁合集 / SuQing’s Project Zomboid Patch Collection

[简体中文](README.md) · [English](README.en.md)

## B42.23.0 · 2026-12-26

[2026.12.26-86](https://steamcommunity.com/sharedfiles/filedetails/?id=3832223928) · [发布核验](publishing/42.23.0-3832223928.json)

更新 6 项。少前 0.8.8 的配件、校准和强化可以叠加，修复 0.8.7 配件检查递归。新增 Guerno 和 Njord 配件适配。咖啡因片不再用于拆卸音乐设备。玩具液位提示支持至 1.9.1。单人批量转移、晾晒架保护及枪械强化刷新适配 PZO 427c0395-dirty 与 ZombieBuddy 2.3.4。请核对并重新批准更新的 JAR。

| Mod ID | 版本 | 改动 |
| --- | --- | --- |
| [SuQingMFSFirearmUpgrade_4221](docs/patches/SuQingMFSFirearmUpgrade_4221.md) | 0.14.3 | 修复少前 0.8.7 反复装入配件检查导致的递归。少前 0.8.8 重新计算属性后保留强化与校准，拆下功能配件仍保留强化。需要匹配的 Java 刷新桥。 |
| [SuQingGFL2MFSParts_4222](docs/patches/SuQingGFL2MFSParts_4222.md) | 0.1.2 | 为 GFL2.Guerno 和 GFL2.Njord 增加 MFS 功能配件适配，保留武器原外观。 |
| [SuQingRecipeInputGuard_4221](docs/patches/SuQingRecipeInputGuard_4221.md) | 1.1.0 | 启用 New Music 时，拆卸电子设备不再接受咖啡因片。保留 Sapph 草莓配方修复。 |
| [SuQingToyFluidTooltip_4223](docs/patches/SuQingToyFluidTooltip_4223.md) | 1.0.2 | 支持 My So-Called Toy 1.8.2、1.9.0 和 1.9.1 的液位提示，保留模型拼装进度。请放在 P4MySoCalledToy 正前方。 |
| [Codex_InventoryTransferPerformance_4221](docs/patches/Codex_InventoryTransferPerformance_4221.md) | 1.3.0 | 批量转移的可选 Java 加速支持 PZO 427c0395-dirty，转移规则不变。 |
| [SuQingDryingRackSaveGuard_4222](docs/patches/SuQingDryingRackSaveGuard_4222.md) | 0.2.2 | 晾晒架保护适配 PZO 427c0395-dirty，日志显示实际通过检查的版本。 |

### 仅 GitHub 源码

以下两项只更新已公开的源码和重建工具。工坊合集仍为 75 项。

- [CodexPZOptimization_CN_4221](docs/patches/CodexPZOptimization_CN_4221.md) · 1.4.14 · 简体中文设置适配 PZO 427c0395-dirty，含寻路响应和 Linux 光照内存选项。只提供翻译辅助脚本，需另装 PZO。
- [SuQingMoreItemInfoText_4222](docs/patches/SuQingMoreItemInfoText_4222.md) · 1.2.2 · 修复星河与枪械配件详情合并时提示框持续上移的问题。需用本地 More Item Information 原件重建。

离线检查通过，Steam 匿名下载的 869 个文件全部匹配。游戏内效果待验证。

## 以往发布与使用说明

## B42.23.0 · 2026-12-23

[2026.12.23-85](https://steamcommunity.com/sharedfiles/filedetails/?id=3832223928) · [发布核验](publishing/42.23.0-3832223928.json)

8 项兼容更新。CleanUI 2.11.0 下保留融合物品栏选区，修复混合堆叠右键和滚动侧栏拖放，适配批量转移。转移、晾晒架保护和 MFS 升级刷新适配 PZO c6429016-dirty。瞄准与模拟支持 Viewpoint 0.1.7.2 最新热修（2acbefd1）。更新 Java 组件后请按加载器提示重新批准。

| Mod ID | 版本 | 改动 |
| --- | --- | --- |
| [SuQingUIInteractionFixes](docs/patches/SuQingUIInteractionFixes.md) | 1.0.9 | 刷新融合物品栏后恢复可见选区与 Shift 起点。 |
| [SuQingLuckyStrikeMenuFix_4221](docs/patches/SuQingLuckyStrikeMenuFix_4221.md) | 0.2.2 | 右键展开同名的食物和非食物堆叠时保留原有操作。 |
| [SuQingCleanUIContainerDrag_4222](docs/patches/SuQingCleanUIContainerDrag_4222.md) | 1.0.4 | 按侧栏滚动距离校正容器按钮的插入位置。 |
| [Codex_InventoryTransferPerformance_4221](docs/patches/Codex_InventoryTransferPerformance_4221.md) | 1.3.0 | 适配 CleanUI 2.11.0 的批量转移。可选 Java 加速支持 PZO c6429016-dirty。 |
| [SuQingDryingRackSaveGuard_4222](docs/patches/SuQingDryingRackSaveGuard_4222.md) | 0.2.2 | 晾晒架存档保护需要 ZombieBuddy 2.3.4 和 PZO c6429016-dirty。 |
| [SuQingMFSFirearmUpgrade_4221](docs/patches/SuQingMFSFirearmUpgrade_4221.md) | 0.14.1 | 枪械升级刷新支持 PZO c6429016-dirty。保留原工坊音效。 |
| [SuQingViewpointAimEnhancement_4222](docs/patches/SuQingViewpointAimEnhancement_4222.md) | 0.1.2 | 适配 Viewpoint 0.1.7.2 热修版的瞄准校验。 |
| [SuQingViewpointSimulation_4222](docs/patches/SuQingViewpointSimulation_4222.md) | 0.1.2 | 适配 Viewpoint 0.1.7.2 热修版的模拟校验。 |

### 仅 GitHub 源码

下列三个项目提供原创代码和重建说明，工坊合集仍为 75 项。

- [CodexPZOptimization_CN_4221](docs/patches/CodexPZOptimization_CN_4221.md) · 1.4.7 · 简体中文设置翻译适配 PZO c6429016-dirty。仅提供原创翻译辅助脚本，需另备 PZO。未附带上游菜单或完整安装包。
- [SuQingMoreItemInfoText_4222](docs/patches/SuQingMoreItemInfoText_4222.md) · 1.2.1 · 适配星河属性和套装效果的合并绘制。使用本机 More Item Information 原件生成 ItemInfo.lua。
- [SuQingNarcoticsMoodlesCompat_4222](docs/patches/SuQingNarcoticsMoodlesCompat_4222.md) · 1.1.0 · 在角色时钟下方排列 They Knew 和 N&C 的状态图标。仅在启用 Moodles in Lua 时运行对应纹理修复。使用旧版 1.0.1 的本地修复文件生成 MoodlesIn.lua。

已核对离线测试及 Steam 匿名下载文件。实际游戏表现待验证。

## 以往发布与使用说明

## B42.23.0 · 2026-12-20

[2026.12.20-84](https://steamcommunity.com/sharedfiles/filedetails/?id=3832223928) · [发布核验](publishing/42.23.0-3832223928.json)

更新 14 个已有子模组。适配 MFS 枪灯、瞄具和弹匣显示，保留少前强化和配件。更新吉利服及护具叠穿、裁缝减重、物品转移、晾晒架保护与分项速度、Project Iron 0.9.0 汉化和训练强化。Viewpoint 瞄准及模拟支持 0.1.7.2。使用 Java 组件前请核对版本并重新批准对应 JAR。

原工坊条目包含 75 个可选子模组。其中 74 个提供 42.23 分支，旧版手柄提示修复保留原分支。按需启用并核对前置。

| Mod ID | 版本 | 前置 |
| --- | --- | --- |
| `Codex_MFSOpticsFix_4221` | 1.0.3 | ModernFirearmsSystem |
| `Codex_InventoryTransferPerformance_4221` | 1.3.0 | CleanUI |
| `Codex_MFS_AmmoVisual_Compat_4221` | 1.0.3 | ModernFirearmsSystem |
| `Codex_MFS_AttachedLight_Hotkey_4221` | 1.0.3 | ModernFirearmsSystem |
| `SuQingClothingSlotCompat_4222` | 1.5.0 | — |
| `SuQingDryingRackSaveGuard_4222` | 0.2.2 | ZombieBuddy, PZO b14d4982 |
| `SuQingGFL2MFSParts_4222` | 0.1.1 | ModernFirearmsSystem, GFL2Exilium |
| `SuQingLeatherRackSpeed_4222` | 1.1.0 | — |
| `SuQingMFSFirearmUpgrade_4221` | 0.14.1 | ModernFirearmsSystem, Nekomata Ridge |
| `SuQingProjectIronCN_4221` | 1.0.2-rc.5 | SweatWorkz |
| `SuQingProteinTrainingBoost` | 1.1.1-rc.5 | VanillaFoodsExpanded |
| `SuQingTailorClothingWeight_4222` | 1.2.1 | TerziMasasi |
| `SuQingViewpointAimEnhancement_4222` | 0.1.2 | Viewpoint, ZombieBuddy |
| `SuQingViewpointSimulation_4222` | 0.1.2 | Viewpoint, ZombieBuddy |

晾晒架可设 1–10 倍速，默认皮革 2 倍、植物 1 倍。Java 组件需 ZombieBuddy 2.3.4。审批后重启，旧版 PZO 用户请先确认兼容版本。单人组件不代表可联机。

Steam 匿名下载已逐文件核对。离线检查通过，实机待验。完整游戏文件从工坊获取。[分支清单](publishing/branches-42.23.0.json)

## 历史版本及使用说明

## B42.23.0 · 2026-12-17

工坊 2026.12.17-83 · [公开包核验](publishing/42.23.0-3832223928.json)

[蘇清的拼音搜索与界面兼容补丁](docs/patches/PinyinSearch_SafeSources_4221_LocalFix.md) 1.1.2 修复点击材料后搜索框出现 `!Base.WoodenBarCastMold` 等完整物品 ID 却没有结果的问题。材料和产物搜索都按完整 ID 精确匹配。保留普通名称、拼音、物品 ID 片段搜索、工作台配方范围、分类及背包高亮。 适用于 B42.23.0 简繁中文界面，需拼音搜索 `yxjs_PinYinSearch`。兼容原版制作和 Neat Crafting 1.7.10。保留原 Mod ID 与加载顺序，更新后完全重启游戏。离线验证通过，游戏内待验。

## B42.23.0 · 2026-12-15

[3832223928 · 2026.12.15-77](https://steamcommunity.com/sharedfiles/filedetails/?id=3832223928) · [SHA-256](publishing/42.23.0-3832223928.json)

新增 42.23.0 分支，保留旧版分支与 Mod ID。保留此前的联机修复。Viewpoint 扩展仍限旧版。Java 组件需匹配的加载器并重新批准，晾晒保护另需 PZO 25212dd7。依赖未适配的组件请等待上游更新。已离线检查版本选择、Lua 编译和配置，实机待验收。

[分支文件清单](publishing/branches-42.23.0.json)列出工坊文件及校验值。完整安装包请使用上面的原工坊条目。部分资源和编译产物仅随工坊包分发。

[仅在源码库维护的兼容分支](publishing/source-only-42.23.0.json)沿用现有公开文件范围，未加入工坊包。

---

## 2026.11.30-66 · B42.22.2 单人

已发布 2026.11.30-66。从 Steam 下载的 408 个文件均与发布包一致。[创意工坊](https://steamcommunity.com/sharedfiles/filedetails/?id=3832223928) · [核验记录](publishing/verification-20261130.json)

本期合集共 66 个可选补丁，更新 11 项，新增 14 项。各项前置见对应说明，可按需启用。

### 已更新

- [批量转移库存刷新优化](docs/patches/Codex_InventoryTransferPerformance_4221.md) 1.2.7 · CleanUI 2.10.8 批量转移刷新合并
- [蘇清的提示框与融合物品栏修复](docs/patches/SuQingUIInteractionFixes.md) 1.0.6 · CleanUI 2.10.8 背包选区与 Shift 连选
- [蘇清的好彩香烟菜单修复](docs/patches/SuQingLuckyStrikeMenuFix_4221.md) 0.1.1-rc.5 · CleanUI 2.10.8 混组香烟右键菜单
- [蘇清的 CleanUI 容器拖动排序修复](docs/patches/SuQingCleanUIContainerDrag_4222.md) 1.0.2 · CleanUI 2.10.8 侧栏滚动后拖排
- [蘇清的现代枪械强化补丁](docs/patches/SuQingMFSFirearmUpgrade_4221.md) 0.14.0 · 少前枪械强化、附近材料与配件联动。超载音效从猫又岭读取
- [蘇清的 Live Wire × ISA 统一电网](docs/patches/SuQingLiveWireISACompat_4221.md) 0.1.3-rc.21 · 兼容 LiveWire 2.3.2，修复并网、ISA 电池及 Monitor
- [蘇清的 Live Wire × Waterpipes 水路桥接 [单人]](docs/patches/SuQingLiveWireWaterBridge.md) 0.1.1-rc.16 · LiveWire 2.3.2 与 Waterpipes 水路兼容
- [蘇清的 LiveWire 长距离接电 [单人]](docs/patches/SuQingLiveWireLongCable.md) 0.1.0-rc.11 · LiveWire 2.3.2 远距离布线
- [蘇清的 Project Iron 简体中文补丁](docs/patches/SuQingProjectIronCN_4221.md) 1.0.2-rc.1 · 补齐 Project Iron 0.7.0 白色器械翻译
- [蘇清的蛋白饮料训练强化 [单人]](docs/patches/SuQingProteinTrainingBoost.md) 1.1.1-rc.2 · 恢复 Project Iron 0.7.0 训练加成
- [蘇清的便携病毒侦测器](docs/patches/SuQingPortableVirusDetector_4222.md) 0.2.0 · 旧 MFS 雷达可保存开关、位置与探测记录。同类独立腕表雷达请择一使用

### 已新增

- [蘇清的晾晒架存档保护](docs/patches/SuQingDryingRackSaveGuard_4222.md) 0.1.0-rc.2
- [蘇清的少前枪械 MFS 配件适配](docs/patches/SuQingGFL2MFSParts_4222.md) 0.1.0
- [蘇清的等距投掷预览](docs/patches/SuQingIsometricThrowPreview_4222.md) 0.1.1
- [蘇清的现代枪械弹药盒统一补丁](docs/patches/SuQingMFS762Box50_4222.md) 1.1.0
- [蘇清的单点扳机补丁](docs/patches/SuQingMFSSingleTrigger_4222.md) 1.1.0
- [蘇清的枪械升级扩展](docs/patches/SuQingMFSFirearmUpgradeWeight_4222.md) 0.1.0
- [蘇清的能量弹匣电池快装](docs/patches/SuQingMFSEnergyBatteryReload_4222.md) 0.1.0
- [批量操作菜单汉化 / More Batch Operation Menus Translation](docs/patches/SuQingOpenMoreOptionsCN_4222.md) 1.0.0
- [蘇清的 REAP 护臂电子表兼容补丁](docs/patches/SuQingREAPWatchCompat_4222.md) 0.1.0
- [蘇清的衣物减重](docs/patches/SuQingTailorClothingWeight_4222.md) 1.0.1
- [蘇清的裁缝工作台 VGE 简中补丁](docs/patches/SuQingTailorVGE_CN_4222.md) 1.0.0
- [蘇清的裁缝工作台简中补丁](docs/patches/SuQingTerziMasasiCN_4222.md) 1.0.0
- [蘇清的双马尾头饰帽檐灯适配](docs/patches/SuQingKoroeCapLight_4222.md) 0.1.0
- [蘇清的猫又岭挂画搬运修复 / Nekomata Ridge Poster Pickup Fix](docs/patches/SuQingNekomataPosterFix_4222.md) 0.1.0

[车辆电台修复](docs/patches/SuQingVehicleRadioCompat_4222.md)、[三项裁缝生成器](docs/patches/SuQingTailorClothingCompat_4222.md)和[孤独摇滚曲包构建器](docs/patches/SuQingBocchiTrueMusic.md)使用本机已安装的原作构建。本轮已做离线校验，玩法验收按功能分别记录。

## 2026.11.23-52

[已核验的工坊发布](publishing/workshop.json)沿用原条目，包含 52 个可选子模组。本次更新了其中两项。

- [挂点物品分组与穿戴菜单修复](docs/patches/Codex_AttachedGrouping_4221.md) 1.0.0 将兼容声明扩至 B42.22，三个重建文件均通过校验。
- [现代枪械强化](docs/patches/SuQingMFSFirearmUpgrade_4221.md) 0.12.1 加入随强化等级降低枪声噪音的规则、靛蓝逐罪专属升级和能量弹匣配方。需要现代枪械系统和猫又岭，超载音效调用已安装的猫又岭原声。B42.22.2 单人离线校验通过，游戏内听感待验收。

## 2026.11.21-52

更新 Live Wire 2.2.0 的统一电网、Waterpipes 水路与长距离接电。枪械强化更新至 0.7.1，并新增统一的武器擦拭与保养。 新增条目标注了离线与玩法验收状态。

- [蘇清的擦拭修复](docs/patches/SuQingMeleeWeaponWipe_4222.md)
- [蘇清的近战强化](docs/patches/SuQingMeleeUpgrade_4222.md)
- [蘇清的便携病毒侦测器](docs/patches/SuQingPortableVirusDetector_4222.md)
- [蘇清的瞄准增强补丁](docs/patches/SuQingViewpointAimEnhancement_4222.md)

## 11 月 18 日适配更新

- CleanUI 2.10.7 的批量转移、容器侧栏拖放、近邻选区和混组菜单防护已更新。收藏配方提示支持原版液体和能源栏的提示流程。
- 已核对 Live Wire 2.1.5 的统一电网、Waterpipes 联动和长距离接电。混合电网传送门充电需要匹配 0.1.6-rc.11。
- 新增皮革晾晒、增强消防斧耐久保险、现代枪械弹药名称与重量、KNOXWAVE 和 Viewpoint 模拟频率的独立补丁源码。配套背包 EX 桥接保留在各自子模组中。
- 现代枪械自动装弹、物品详情提示及 N&C 状态图标的完整覆盖由本机已装的上游脚本和本仓库的差异重建。查看[第三方来源](docs/THIRD_PARTY.md)。游戏内行为验证与线上版本见各补丁说明和[工坊清单](publishing/workshop.json)。

## 11 月 15 日兼容与功能更新

撬锁拓展 0.1.5、N&C 状态面板 1.1.1 与当前正式档使用的适配源码已纳入。美沙酮增强与两项 Live Wire 桥接按需启用。焊工面罩修复通过 [独立重建](docs/patches/Codex_WeldingMaskTextureFix_4222.md) 生成。

## CleanUI 2.10.5 兼容更新

批量转移库存刷新优化 1.2.4、提示框与融合物品栏修复 1.0.3、好彩香烟菜单修复 0.1.1-rc.2 支持已审查的 CleanUI 2.10.5 分支。B42.21.0 与 B42.22.2 离线回归通过，待游戏内验收。

## 2026-11-12 兼容更新

本轮更新在 B42.22.2 离线复核了 26 个既有子模组，保留它们原有的 B42.21 范围。新增撬锁拓展 0.1.3 和现代枪械强化 0.6.0，两者均可单独启用。车门撬锁和旧版枪械强化已有游戏内验证，当前挂锁修复、枪械维护与投掷物制作仍待游戏内复测。

- [撬锁拓展补丁](docs/patches/SuQingVanillaPryUpgrade.md)
- [现代枪械强化补丁](docs/patches/SuQingMFSFirearmUpgrade_4221.md)

- [返鲜餐盒外挂减重修复](docs/patches/SuQingLunchboxAttachedWeight_4222.md) 0.1.0-rc.1。B42.22.2 单人，配套返鲜餐盒与 ZombieBuddy 2.3.4。原生负重离线验证通过，游戏内待验收。

## 2026-11-07 新增子模组

两项均为 0.1.0，适用于 B42.21 单人。启用前按需选择，游戏内验收待完成。合集当前线上版本以[已核验发布清单](publishing/workshop.json)为准。

- [蘇清的好彩香烟菜单修复](docs/patches/SuQingLuckyStrikeMenuFix_4221.md) 区分中文单根与盒装名称，并保护已审查的 CleanUI 2.10.4 混合好彩组菜单。需要 CleanUI 和 More MRE。离线通过 22 场景／239 断言。
- [蘇清的收藏配方材料标记修复](docs/patches/SuQingFavouriteRecipeMaterials_4221.md) 恢复自定义模块收藏配方材料的绿勾及悬停提示。无必需前置。原版和当前 PZO Kahlua 各通过 7 场景／46 断言。

## 2026年11月6日发布状态

当次源码快照登记40项：32项补丁合集可选子模组已原生上传并公开核验，3项仍随EX提供，5项再分发暂缓。11月3日25项旧清单保存在publishing/history；candidate-20261106.json保留发布前选择快照，当前线上以publishing/workshop.json为准。4个新主模组为私密已上传验证候选；普通容器1.0.3已在原ID上传成功并公开核验。详见[本次发布状态](publishing/release-status-20261106.json)；源码和上传均不代替单项游戏验收。

面向 **Project Zomboid Build 42.21 单人环境**，2026-11-03 发布快照收录蘇清维护的 **33 个独立 Mod ID**：兼容修复、汉化、菜单与性能优化、药物状态面板及其他小型扩展。每个补丁可单独选择，不是一个要求全部启用的合并模组。

[14 个源码仓库与 53 个 Mod ID](docs/project-index.md) · [2026-11-02 01:10 的单人档启用快照](docs/current-single-player-modlist.md) · [作者 Steam 合集](https://steamcommunity.com/sharedfiles/filedetails/?id=3823981387)

个人安装状态与后续安排见[源码范围与个人安装状态](docs/project-index.md)。2026-11-03用户已授权本轮统一Git与Steam更新；已正常实现所需效果的个人组合可保留原版本。音乐与饵托仍待游戏内验收；负重训练个人0.3.1反馈正常，源码0.3.2新美术待视觉验收。上传与源码同步不代替玩法验收。

## 2026-11-04 新增来源记录（现已纳入32项公开包）

以下条目已纳入当前源码、重建清单及11月6日32项公开包。下文33项与11月3日记录保留历史快照含义；当前全部53个Mod ID及线上/个人差异以项目索引为准。

| 本地新增 | Mod ID | 验证边界 |
| --- | --- | --- |
| [Viewpoint 旧版手柄提示修复](docs/patches/Codex_ViewpointLegacyPromptFix_4221.md) | `Codex_ViewpointLegacyPromptFix_4221` | 依赖 `ProjectViewpointQOLLegacy0.1.6`；原游戏 Kahlua 的 19 项离线行为回归通过，游戏内验收待完成 |
| [酿酒技能书50倍](docs/patches/Codex_ChinaBrewingBooks50_4221.md) | `Codex_ChinaBrewingBooks50_4221` | 依赖 `Chinesecuisine4213`；v0.1.1：23 情景 / 808 断言离线通过，修正 Script.Item 排他上限校验；先恢复原倍率并保存再停用，游戏内验收待完成 |

## 主模组与补丁怎样搭配

**先选主模组，再按使用场景选补丁。** 下表中的“条件需要”只针对对应组合，不代表其他玩家也必须安装。`require` 是声明前置；`loadModAfter` 只是加载关系提示，不应把所有顺序提示都当作必装项。

| 主模组或使用场景 | 应选项目与关系 |
| --- | --- |
| [普通容器升级](https://github.com/suching8848/suqing-container-upgrade) | 基础功能不强制依赖合集。线上现行为1.0.1；本地源码和个人1.0.3已部署，新增返鲜餐盒普通五档。四项旧普通适配在1.0.1起内置；旧普通注册器按原门禁跳过，同包HavenFall EX桥接仍独立工作，不能整包停用 |
| [EX 背包升级](https://github.com/suching8848/suqing-backpack-super-upgrade)＋猫又岭 | 容量包装链兼容用 `CodexNekomataEXCompat_4221`；要增加猫猫背包 EX 配方，还需 `CodexNekomataEXUpgrade_4221`。扩展明确依赖兼容层、猫又岭及 EX |
| EX＋HavenFall 大背包 | 条件需要 `Codex_SuQingWearableCompat_4221`。它声明依赖普通容器升级、EX 和 HavenFall，EX 桥接独立于旧普通注册适配器。不能因为想用桥接就忽略这些前置，或强行与自动容器实验版组合 |
| [自动容器实验版](https://github.com/suching8848/suqing-container-auto-upgrade) | 与普通容器版是替代关系，不能同时启用；当前正式档未启用该实验版 |
| MFS 与[减重挂件](https://github.com/suching8848/suqing-modern-firearms-weight-charms) | 挂件只强制 MFS。瞄具标签、弹药视觉、枪灯快捷键各补丁针对独立问题；[固定收购](https://github.com/suching8848/suqing-mfs-fixed-buyback)也是独立项目，均不应误当成挂件的通用前置 |
| N&C’s Narcotics | 汉化与状态面板均依赖 N&C 原作，按需选择；状态面板只读显示，不是药物本体 |
| XFACTION Dynamic Traits | 汉化、进度保护分别针对原作；人物菜单补丁另声明需要 XFACTION 汉化。不能只拷贝菜单补丁而遗漏它的前置 |
| [灌溉养护](https://github.com/suching8848/suqing-sprinkler-fertilizer)与 Batch Farming | 灌溉养护强制 Water Pipes；本合集的批量农耕菜单筛选只给 `vac_batch_farming` 用，不是灌溉养护的必装项 |
| [冷藏升级](https://github.com/suching8848/suqing-refrigeration-upgrade) | 没有强制的合集补丁；标准穿戴容器由原游戏或来源模组提供，特殊转换组合按该项目说明验证 |
| PZ Optimization 汉化 | 依赖匹配的外部引擎/UI 版本 154126d0；元数据没有 `require` 不代表无需安装引擎补丁。更新或移除引擎前先核对并停用此覆盖层 |
| Chemical 独立兼容构建 | 构建需要已安装的原始资源；独立版不把来源素材公开复制进 Git。游戏使用独立构建时，按子说明保持原 C.B.R.T. Chemical 关闭 |

每项子说明同时记录 Mod ID、原始 `require`、加载关系、实际功能和验证边界。保留你已有的相对顺序，仅按所选项目满足依赖；不要全选合集或自动重排整份名单。

## 获取可安装文件

仓库保存自制源码、必要的差异文件、原作来源与精确哈希。涉及上游完整车辆脚本、界面覆盖、模型/贴图、针剂回退参考文件的项目，通过本机已安装原作重建，不附带一份无来源说明的第三方整包。

需要 **Python 3.10+**。以下命令只读来源，在全新独立目录生成补丁；不会订阅、下载、部署到游戏或修改存档。

只生成一个不需要外部文件重建的小补丁：

```powershell
python tools/rebuild.py --mod-id Codex_MFSOpticsFix_4221 --output ../suqing-selected-patches
```

重建并校验清单内全部条目（含下文 33 项发布快照及上述本地新增）。将示例 Steam 库路径换成自己的实际安装路径；输出目录必须尚不存在：

```powershell
python tools/rebuild.py --check --workshop-root "D:/SteamLibrary/steamapps/workshop/content/108600" --game-root "D:/SteamLibrary/steamapps/common/ProjectZomboid"
python tools/rebuild.py --output ../suqing-patches-built --workshop-root "D:/SteamLibrary/steamapps/workshop/content/108600" --game-root "D:/SteamLibrary/steamapps/common/ProjectZomboid"
```

`--mod-id` 可以重复指定，只构建选中的子项。重建器对来源与输出逐文件检查 SHA-256，来源版本不符会明确失败，不自动套用模糊差异；不要为绕过检查而关闭校验。

成功后，输出目录中的各个子文件夹才是可安装的独立模组。正常退出游戏，再将需要的完整子文件夹放入自己的 `Zomboid/mods`，保留版本与 `common` 目录，满足原作前置后按需启用。不要把整个仓库、`src` 或 `patches` 文件夹直接当作一个模组安装；不要保留同 Mod ID 的重复来源。

## 33 项补丁索引

| 中英名称 / Bilingual name | Mod ID | 声明前置 / Declared requirements |
| --- | --- | --- |
| [蘇清的洗衣皂中文文本修复补丁 / SuQing’s Washing Soap Chinese Text Fix Patch](docs/patches/Codex_AmmoBox_CN_TextFix_4221.md) | `Codex_AmmoBox_CN_TextFix_4221` | `B42ModTrans_CN` |
| [蘇清的挂点物品分组与穿戴菜单修复补丁 / SuQing’s Attached Item Grouping and Wear Menu Fix Patch](docs/patches/Codex_AttachedGrouping_4221.md) | `Codex_AttachedGrouping_4221` | `CleanUI` |
| [蘇清的房车手套箱容器兼容补丁 / SuQing’s Campers Glovebox Compatibility Patch](docs/patches/Codex_Campers_Glovebox_4221.md) | `Codex_Campers_Glovebox_4221` | `KI5campers` |
| [蘇清的中华菜与N&C种子提示兼容补丁 / SuQing’s Chinese Cuisine and N&C Seed Tooltips Patch](docs/patches/Codex_ChineseCrop_Tooltip_4221.md) | `Codex_ChineseCrop_Tooltip_4221` | `Chinesecuisine4213`, `MoreItemInformation` |
| [蘇清的Fashionoid储液提示兼容补丁 / SuQing’s Fashionoid Fluid Tooltip Compatibility Patch](docs/patches/Codex_FashionoidFluidTooltip_4221.md) | `Codex_FashionoidFluidTooltip_4221` | `Fashionoid42` |
| [蘇清的MFS瞄具标签修复补丁 / SuQing’s MFS Optics Tag Fix Patch](docs/patches/Codex_MFSOpticsFix_4221.md) | `Codex_MFSOpticsFix_4221` | `ModernFirearmsSystem` |
| [蘇清的Mustang引擎盖配方输入保护补丁 / SuQing’s Mustang Hood Recipe Guard Patch](docs/patches/Codex_MustangRecipeGuard_4221.md) | `Codex_MustangRecipeGuard_4221` | `ATA_Mustang` |
| [蘇清的N&C药物状态面板补丁 / SuQing’s N&C Drug Status Panel Patch](docs/patches/Codex_NarcoticsStatus_4221.md) | `Codex_NarcoticsStatus_4221` | `N&CsNarcotics` |
| [蘇清的针剂减重与肾上腺素笔兼容补丁 / SuQing’s Stim Weight and Adrenapen Compatibility Patch](docs/patches/Codex_StimCompatibility_4221.md) | `Codex_StimCompatibility_4221` | `TarkovCombatStims`, `AdrenalineShot` |
| [蘇清的旧普通容器桥接与HavenFall EX兼容补丁 / SuQing’s Legacy Container Bridge and HavenFall EX Compatibility Patch](docs/patches/Codex_SuQingWearableCompat_4221.md) | `Codex_SuQingWearableCompat_4221` | `SuQingContainerUpgrade_4221`, `ExSuQingBackpackSuperUpgrade_4221`, `HavenFall` |
| [蘇清的XFACTION进度记录保护补丁 / SuQing’s XFACTION Progress Record Guard Patch](docs/patches/Codex_XFDynamicRecordGuard_4221.md) | `Codex_XFDynamicRecordGuard_4221` | `XFACTION_DynamicTraits` |
| [蘇清的Chemical独立兼容构建补丁 / SuQing’s Chemical Independent Compatibility Build Patch](docs/patches/CodexCBRTIndependent_4221.md) | `CodexCBRTIndependent_4221` | 未声明 Mod ID；另看外部构建/引擎要求 / None declared; see external build/engine requirements |
| [蘇清的人物菜单调整补丁 / SuQing’s Character Menu Tweaks Patch](docs/patches/CodexCharacterMenuTweaks_4221.md) | `CodexCharacterMenuTweaks_4221` | `XFACTION_DynamicTraits`, `CodexXFACTION_CN_4221` |
| [蘇清的N&C中文补丁 / SuQing’s N&C Chinese Translation Patch](docs/patches/CodexNarcotics_CN_4221.md) | `CodexNarcotics_CN_4221` | `N&CsNarcotics` |
| [蘇清的猫又岭与EX兼容桥接补丁 / SuQing’s Nekomata Ridge and EX Compatibility Patch](docs/patches/CodexNekomataEXCompat_4221.md) | `CodexNekomataEXCompat_4221` | `Nekomata Ridge`, `ExSuQingBackpackSuperUpgrade_4221` |
| [蘇清的猫猫背包EX升级扩展补丁 / SuQing’s Nekomata Backpack EX Upgrade Extension Patch](docs/patches/CodexNekomataEXUpgrade_4221.md) | `CodexNekomataEXUpgrade_4221` | `CodexNekomataEXCompat_4221`, `Nekomata Ridge`, `ExSuQingBackpackSuperUpgrade_4221` |
| [蘇清的PZ Optimization设置汉化补丁 / SuQing’s PZ Optimization Chinese Settings Patch](docs/patches/CodexPZOptimization_CN_4221.md) | `CodexPZOptimization_CN_4221` | 未声明 Mod ID；另看外部构建/引擎要求 / None declared; see external build/engine requirements |
| [蘇清的True 3D Items百分号提示修复补丁 / SuQing’s True 3D Items Percent Tooltip Fix Patch](docs/patches/CodexTranslatorPercentFix_4221.md) | `CodexTranslatorPercentFix_4221` | `ProjectFullHD` |
| [蘇清的XFACTION动态特性汉化补丁 / SuQing’s XFACTION Dynamic Traits Chinese Translation Patch](docs/patches/CodexXFACTION_CN_4221.md) | `CodexXFACTION_CN_4221` | `XFACTION_DynamicTraits` |
| [蘇清的DAMN原版轮胎维修兼容补丁 / SuQing’s DAMN Vanilla Tire Repair Compatibility Patch](docs/patches/Codex_DAMN_VanillaTires_4221.md) | `Codex_DAMN_VanillaTires_4221` | `damnlib` |
| [蘇清的Erika家具与可选调试生成器修复补丁 / SuQing’s Erika Furniture and Optional Debug Generator Fix Patch](docs/patches/Codex_DebugMenu_Generator_4221.md) | `Codex_DebugMenu_Generator_4221` | 未声明 Mod ID；另看外部构建/引擎要求 / None declared; see external build/engine requirements |
| [蘇清的批量转移库存刷新优化补丁 / SuQing’s Bulk Transfer Inventory Refresh Optimization Patch](docs/patches/Codex_InventoryTransferPerformance_4221.md) | `Codex_InventoryTransferPerformance_4221` | `CleanUI` |
| [蘇清的MFS弹药盒与弹匣显示兼容补丁 / SuQing’s MFS Ammo Box and Magazine Visual Compatibility Patch](docs/patches/Codex_MFS_AmmoVisual_Compat_4221.md) | `Codex_MFS_AmmoVisual_Compat_4221` | `ModernFirearmsSystem` |
| [蘇清的MFS附加手电快捷键修复补丁 / SuQing’s MFS Attached Flashlight Hotkey Fix Patch](docs/patches/Codex_MFS_AttachedLight_Hotkey_4221.md) | `Codex_MFS_AttachedLight_Hotkey_4221` | `ModernFirearmsSystem` |
| [蘇清的Noir枪带单人兼容补丁 / SuQing’s Noir Sling Single-player Compatibility Patch](docs/patches/Codex_NoirSling_SP_Compat_4221.md) | `Codex_NoirSling_SP_Compat_4221` | `noirrsling4-42.13patch` |
| [蘇清的拼音搜索与界面兼容补丁 / SuQing’s Pinyin Search UI Compatibility Patch](docs/patches/PinyinSearch_SafeSources_4221_LocalFix.md) | `PinyinSearch_SafeSources_4221_LocalFix` | `yxjs_PinYinSearch` |
| [蘇清的原始装备储液提示修复补丁 / SuQing’s Primitive Equipment Fluid Tooltip Fix Patch](docs/patches/Codex_PrimitiveTooltip_4221.md) | `Codex_PrimitiveTooltip_4221` | `SuPrimitiveEquipment` |
| [蘇清的批量农耕菜单筛选补丁 / SuQing’s Batch Farming Menu Filter Patch](docs/patches/SuQingBatchFarmingMenu_4221.md) | `SuQingBatchFarmingMenu_4221` | `vac_batch_farming` |
| [蘇清的They Knew沙盒文本修复补丁 / SuQing’s They Knew Sandbox Text Fix Patch](docs/patches/Codex_TheyKnew_CN_TextFix_4221.md) | `Codex_TheyKnew_CN_TextFix_4221` | `TheyKnewContinued` |
| [蘇清的True Music耳机单人兼容补丁 / SuQing’s True Music Headphones Single-player Compatibility Patch](docs/patches/Codex_TrueMusic_Headphones_4221.md) | `Codex_TrueMusic_Headphones_4221` | `truemusic` |
| [蘇清的蛋白饮料训练强化 / Protein Shake Training Boost](docs/patches/SuQingProteinTrainingBoost.md) | `SuQingProteinTrainingBoost` | `VanillaFoodsExpanded` |
| [蘇清的配方材料输入修复 / Recipe Input Guard](docs/patches/SuQingRecipeInputGuard_4221.md) | `SuQingRecipeInputGuard_4221` | `SapphCooking_B42` |
| [蘇清的饵托量产补丁 / SuQing's Chum Mass Production Patch](docs/patches/SuQingChumMassProduction.md) | `SuQingChumMassProduction` | 无 / None |

## 验证与来源

内容重建检查保证与所记录的运行文件字节一致，不代表上游之后的版本、每个可选组合、多人或专用服务器已通过实际玩法测试。作者此前确认自己的完整 B42.21 单人配置游玩正常；2026-11-02 01:10 的 205 项历史清单记录当时启用状态，各项目的具体游戏内验证状态见子说明。容器自动实验版和 They Knew 文字补丁当前未在正式档启用；前者在独立仓库，后者仍保留于本合集。

本仓库不宣称所有上游代码或美术素材为蘇清原创，也不向第三方文件重新授予统一许可。保留原作归属、版本约束与来源说明。个人配置名单、旧回滚副本和无关 `.bak` 不属于可安装补丁；运行确需的针剂回退参考文件由重建器从匹配的已安装来源恢复。

2026-11-08：[蘇清的蛋白饮料训练强化](docs/patches/SuQingProteinTrainingBoost.md) 1.1.0 加入可选 Project Iron 0.6.0 适配。训练前补剂使用默认设置时，双增益期间力量与体格经验 ×20。继续使用原 Mod ID 与 Vanilla Foods Expanded 前置。

2026-11-03 本地新增：[配方材料输入修复](docs/patches/SuQingRecipeInputGuard_4221.md)，独立于未改动的野马保护补丁；需完全重启，游戏内制作验收待完成。


2026-11-03 发布材料新增：[蘇清的饵托量产补丁](docs/patches/SuQingChumMassProduction.md)。无额外前置；按用户最新说明仍待游戏内验收。与蛋白饮料训练强化、配方材料输入修复一起纳入本轮统一源码与工坊更新；实际提交结果以发布回执为准。

2026-11-06 本地新增：[蘇清的船舱与房车房间兼容补丁](docs/patches/SuQingBoatRVRoomGuard_4221.md)，Mod ID `SuQingBoatRVRoomGuard_4221`。对船舱与3×6房车统一检查共用房间占用，保留原内饰；stock与当前PZO各350项行为断言、19组真实Reader测试通过；用户已反馈入口正常，保存重进、Viewpoint及完整冲突组合仍待验。当前仅本地源码/个人候选，不属于2026-11-03发布快照，未提交、推送或发布。

2026-11-06 本地新增：[造船就地取材补丁](docs/patches/SuQingBoatCraftFromFloor_4221.md)，保留三条船配方的材料、技能、工作面与重量，仅跳过强制全量搬入背包。54项离线断言通过；游戏内待验，未提交或发布。

2026-11-06 船舱兼容补丁更新至0.1.0-rc.2：修复不同Lua字符实现导致的校验误报；stock/pzopt分别350项断言和19组真实Reader测试通过，用户已反馈入口正常，保存重进/Viewpoint/长期仍待验；本地候选未提交或发布。
