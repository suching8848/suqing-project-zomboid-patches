# 蘇清的裁缝工作台服装兼容 / SuQing’s Tailoring Adapters

[简体中文](#简体中文) · [English](#english)

## 简体中文

### 0.2.0 正式档候选

幻想工坊扩展到 442 件原衣物、771 个改造品。二维衣橱扩展到 189 件原衣物、361 个改造品。新支持 40 组可换袖、换帽、整理裙摆等款式，改造后的切换路径继续指向同效果的对应状态。原始装备新增独立 `SuQingTailorPrimitive_4222`，依赖 `SuPrimitiveEquipment` 和 `TerziMasasi`，支持三件皮衣的翻新和一双皮靴的换底，使用原物品型号。0.1.0 的 37 个变体及其配方映射已读回一致。

B42.22.2 原生检查通过。本机正式档与主菜单同步启用 450 项，游戏内穿戴、视角与保存重进待验收。

### 0.1.0 试制范围

0.1.0 面向 B42.22.2 单人和本机 Tailor’s Bench 1.5.1。两个子模组可分别启用，依赖 `TerziMasasi` 与各自的服装模组。进游戏后，可在裁缝工作台按「幻想工坊」或「二维衣橱」搜索配方。现有衣物可以直接拿来改造。

| 子模组 | 服装前置 | 首版衣物 |
| --- | --- | --- |
| `SuQingTailorFantasy_4222` | 幻想工坊 4.0 · `FantasyWorkshopVS42_4.0` · 工坊 3717576490 | JK 青时雨长款、短裙、长裙的实装 L 款，可露凯上衣 S/L、可露凯鞋，能天使衣服 S/M/L。 |
| `SuQingTailorTwoDimension_4222` | 二维衣橱 · `4123567854998` · 工坊 3497748766 | 阿卡迪米克制服外套、裙、短袜、皮鞋，康喜休闲牛仔外套 S/M/L、均码休闲裙，经典水手服短袜。 |

首版覆盖 18 个原衣物 ID、37 个改造品和 18 条配方。两个台都能做夏衬、冬衬、防水及对应拆除，小配饰用专门的冬衬配方。进阶台提供部分棉质或牛仔衣物的翻新、两双鞋的换底。原料、技能、经验、台位和拆除返料沿用裁缝台对应配方。每件衣物选一种改造，换做另一种时先拆回原件。

改造与拆除使用原生 `CopyClothing`，成品引用原服装的模型、贴图与穿戴槽。翻新与换底沿用上游的原型号换新规则。改造品拥有自己的 ID，因此 Fashionoid 的按款幻化可以在成品上单独重设。首版覆盖上表中的稳定款式，可去袖、换帽及具备特殊槽位或功能的装备另行适配。

已有改造品时，先在台上拆回原件、保存，再停用对应补丁。两个子模组均包含简体中文和英文名称及配方。实际穿戴、UI、Viewpoint 和保存重进由游戏内验收确认。

B42.22.2 离线原生加载通过，两个子模组共核对 109 条输入与成品映射。原生衣物状态复制通过 Kahlua 28 条断言。

### 重建

运行 [生成器](../../tools/build_tailor_clothing_compat.py)，让 `--workshop` 指向已安装 Workshop 的 `content/108600`，`--tailor` 指向当前 Tailor’s Bench 的 `42` 分支，`--output` 指向准备重建的空目录，`--report` 指向要输出的 JSON。核对 [目标清单](../../tools/tailor_clothing_targets.json)、源文件哈希、输出映射以及原生加载结果，再替换候选包。

## English

### 0.2.0 formal-save candidate

Fantasy Workshop now covers 442 originals and 771 upgraded variants. 2 Dimension Wardrobe covers 189 originals and 361 variants. Forty garment families preserve upgrades through supported sleeve, hood and skirt state changes. The independent `SuQingTailorPrimitive_4222` adapter requires `SuPrimitiveEquipment` and `TerziMasasi` and refurbishes three leather garments and resoles one boot type using the original item types. The 37 variants and recipe mappings from 0.1.0 remain compatible.

Build 42.22.2 native checks passed. The local formal save and main menu both list 450 enabled mods. In-game wear, rendering and save reload are pending.

### 0.1.0 pilot scope

Version 0.1.0 targets Build 42.22.2 single-player with the installed Tailor’s Bench 1.5.1. Each adapter can be enabled separately. Both require `TerziMasasi` and their own clothing mod. At either bench, search for Fantasy Workshop or 2 Dimension Wardrobe to find the corresponding recipes. Garments already acquired in the save are eligible.

| Adapter | Clothing dependency | Initial garment set |
| --- | --- | --- |
| `SuQingTailorFantasy_4222` | Fantasy Workshop 4.0 · `FantasyWorkshopVS42_4.0` · Workshop 3717576490 | Installed JK Green Rain long top, short skirt and long skirt (L), Clukay tops (S/L) and shoes, and Exusiai outfits (S/M/L). |
| `SuQingTailorTwoDimension_4222` | 2 Dimension Wardrobe · `4123567854998` · Workshop 3497748766 | Academic jacket, skirt, socks and dress shoes, Kangxi denim jackets (S/M/L) and standard skirt, and Classic Sailor ankle socks. |

The two adapters cover 18 original item IDs, 37 upgraded variants and 18 recipes. Summer lining, winter lining, waterproofing, and their removal recipes are available at either bench. Small accessories have their own winter lining recipe. The advanced bench can refurbish selected cotton and denim garments and resole two supported shoe types. Materials, skill requirements, XP, bench requirements, and material returns follow the matching Tailor’s Bench recipes. Apply one upgrade at a time and remove it before applying another.

Upgrades and removals use the game’s `CopyClothing` input flag. Each variant references its source garment’s model, textures and body slot. Refurbishing and resoling follow the upstream same-type replacement rules. Upgraded garments use their own item IDs, so a Fashionoid appearance can be reapplied to the resulting type. The first release covers the stable garment types shown above. Garments with sleeve or hood swaps and functional equipment are reserved for separate compatibility work.

Remove upgrades at a bench and save before disabling the matching adapter. Both adapters include English and Simplified Chinese item and recipe names. Gameplay acceptance covers equipping garments, the bench UI, Viewpoint and reloading a saved game.

Build 42.22.2 offline native loading verified 109 ingredient-to-output mappings across both adapters. The native clothing state copy passed all 28 Kahlua assertions.

### Rebuilding

Run the [generator](../../tools/build_tailor_clothing_compat.py). Point `--workshop` at the installed Workshop `content/108600` directory, `--tailor` at the installed Tailor’s Bench `42` branch, `--output` at an empty rebuild directory and `--report` at the intended JSON report. Review the [target list](../../tools/tailor_clothing_targets.json), source hashes, output mappings and native loading results before replacing the candidate.


三项均可用 `python tools/build_tailor_clothing_compat.py --workshop WORKSHOP_108600 --tailor TAILOR_42 --output OUTPUT --report REPORT.json` 重建。`TAILOR_42` 是含有 `media` 的裁缝工作台分支。按输出清单选择对应子模组，并启用其前置。

To rebuild the three adapters, run the command above against the installed Workshop library and the Tailor’s Bench version folder containing `media`. Choose the matching generated module and enable its clothing and workbench prerequisites. The checked output hashes are in [the build manifest](../tailor-generated-20261130.json).
