# 蘇清的衣物减重 / SuQing’s Clothing Weight Reduction

**1.0.1 · 2026-11-30**

在进阶裁缝工作台，可将当前重量至少为 0.8 的单件衣物减重一半。 适用范围与依赖按本版 mod.info。游戏内验收按各项记录。

Use the advanced Tailor's Bench to halve the current weight of individual garments weighing at least 0.8. See the current mod.info for prerequisites and supported builds. Gameplay checks are tracked per feature.


[简体中文](#简体中文) · [English](#english)

## 简体中文

版本 1.0.1，适用 Project Zomboid B42.22.2 单人。Mod ID `SuQingTailorClothingWeight_4222`，依赖裁缝工作台 `TerziMasasi`。

在进阶裁缝工作台的「衣物改造」搜索「衣物减重」。先脱下要加工的衣物。配方按游戏运行时的衣物自重判定，TrueWeight 已经调整过的数值会作为起点。湿透附加重量与穿上后的负重折算不作为门槛。当前自重达到 0.8 的衣物可减重一半。一次加工一件，每件只加工一次。配方只需要选中的衣物。耐久为 0 的衣物也能加工，减重不会修复耐久。

加工保留原物品实例和完整 ID。耐久、原防护、模型和原有夏衬、冬衬或防水状态继续有效。减重重量和标记随衣物保存。原生换帽、换袖等状态切换沿用减重标记，并按新衣物状态的自重计算一半。同型号通过翻新配方产出的新品沿用翻新逻辑，可在重量达到门槛时加工。

1.0.1 在启动时从已加载的原版和模组预先登记衣物类型。Neat Crafting 的衣物减重选择栏只列当前可加工的衣物，同类型的多件衣物仍可分别选择。

配方可由现有工作台在正常游戏中使用。已加工衣物使用游戏原生自定义重量字段，停用配方后旧物品仍可读取其保存重量。需要整体回退时，按该次安装的存档备份和名单副本处理。

## English

Version 1.0.1 targets Project Zomboid Build 42.22.2 single-player. Mod ID `SuQingTailorClothingWeight_4222`. Requires Tailor’s Bench `TerziMasasi`.

Search for Lighten Clothing under Garment Upgrades at the advanced Tailor’s Bench. Remove the garment before tailoring. The recipe uses the item’s current dry base weight after applicable TrueWeight adjustments, before the worn-weight multiplier. Each clothing item weighing at least 0.8 can be halved once. Select one garment and craft. Garments at zero condition can be lightened and keep their current condition.

The recipe keeps the original item and its ID, condition, protection, model and existing lining or waterproofing. The custom weight and marker are saved with the garment. Native hood and sleeve changes carry the marker forward and use half the new garment state’s base weight. Refurbishing follows the original fresh-item recipe. The resulting garment can be lightened if it reaches the threshold.

Version 1.0.1 registers loaded clothing definitions during startup. With Neat Crafting, the selector lists the eligible items in reach and lets you choose between copies of the same garment.

The weight is saved through the game’s native custom weight field. Turning off the recipe leaves previously stored custom weights readable. Use the deployment backup for a full rollback.
