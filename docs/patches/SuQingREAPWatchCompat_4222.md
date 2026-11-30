# 蘇清的 REAP 护臂电子表兼容补丁

**0.1.0 · 2026-11-30**

双侧 REAP 战术护臂可以和电子表一起佩戴，并修正左右名称。适用 B42.22.2 单人。 适用范围与依赖按本版 mod.info。游戏内验收按各项记录。

Wear a digital watch with both REAP tactical vambraces. Corrects their left/right names. Build 42.22.2 single-player. See the current mod.info for prerequisites and supported builds. Gameplay checks are tracked per feature.


版本 0.1.0，适用 B42.22.2 单人。Mod ID 为 `SuQingREAPWatchCompat_4222`，依赖 [b42] 二维衣橱（Mod ID `4123567854998`，工坊 `3497748766`）。离线核对使用工坊 manifest `3926003467973790123`。

双侧 REAP 战术护臂可以叠戴原版电子表。两件护臂的物品名、制作配方名按实际左右侧显示。电子表继续占原版手腕槽，护臂沿用原物品 ID、模型及防护部位。经典腕表和腕饰在常规装备动作中仍会与同侧 REAP 护臂互斥。

将压缩包内的 `SuQingREAPWatchCompat_4222` 文件夹放入 `%USERPROFILE%\Zomboid\mods`，在目标单人档启用二维衣橱和此补丁。日志出现 `[SuQing REAP Watch] Both REAP forearm locations configured.` 后即可核对穿戴效果。

| 测试物品 | 物品 ID | 数量 |
| --- | --- | --- |
| “REAP”战术护臂(左) | `Base.2dw_reapenforcearmourlar` | 1 |
| “REAP”战术护臂(右) | `Base.2dw_reapenforcearmourlal` | 1 |
| 电子表 (红) | `Base.WristWatch_Left_DigitalRed`，换到右腕后为 `Base.WristWatch_Right_DigitalRed` | 1 |
| 经典腕表 (金)，互斥对照 | `Base.WristWatch_Left_ClassicGold` | 1 |

进档后先戴两件护臂再戴电子表，右键把表换到另一侧手腕。确认两件护臂都仍在装备中，电子表仍能显示时间及设置闹钟。再换成经典腕表，检查只脱下同侧护臂。验证制作菜单的左右名称，然后保存重进检查装备。离线已使用原版 Kahlua、翻译器和装备槽验证，游戏内验收待完成。

停用时，先在补丁启用状态下卸下两件护臂，保存并退出游戏，再在名单中禁用补丁。

## SuQing's REAP Vambrace and Digital Watch Compatibility

Version 0.1.0 for Build 42.22.2 single-player. Requires 2 Dimension Wardrobe, mod ID `4123567854998` and Workshop item `3497748766`. The offline audit used Workshop manifest `3926003467973790123`.

Wear a digital watch with both REAP tactical vambraces. Item names and crafting labels match the equipped side. The watches use the standard wrist slots. The vambraces keep their original item IDs, models and protection areas. Analog watches and wrist jewelry still displace a same-side vambrace through the normal wear actions.

Extract the mod folder into `%USERPROFILE%\Zomboid\mods` and enable it alongside 2 Dimension Wardrobe for the intended save. Equip both vambraces and a red digital watch, switch the watch to the other wrist, check the clock and alarm, then save and reload. Compare with the gold classic wristwatch on the same side. The table above lists the test item IDs. Native Lua, translation and slot checks passed offline. In-game acceptance is pending.

To disable the patch, unequip both vambraces while it is enabled, save and exit, then disable it for the save.
