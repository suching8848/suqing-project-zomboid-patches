# 蘇清的枪械升级扩展 / SuQing's Firearm Upgrade Extension

**0.1.0 · 2026-11-30**

枪械强化达到 +5 时，枪身和已装配件重量减半。需要蘇清的现代枪械强化补丁及 ZombieBuddy 2.3.4。适用 Build 42.22.2 单人模式。 适用范围与依赖按本版 mod.info。游戏内验收按各项记录。

Halves the weight of firearms and their attached parts at upgrade level +5. Requires SuQing's Modern Firearm Upgrade Patch and ZombieBuddy 2.3.4. Build 42.22.2 single-player. See the current mod.info for prerequisites and supported builds. Gameplay checks are tracked per feature.


0.1.0 · Project Zomboid B42.22.2 (3d39148846) · 单人 / single-player

## 中文

可选 Java 扩展。启用蘇清的现代枪械强化补丁及 ZombieBuddy 2.3.4 后，再启用 SuQingMFSFirearmUpgradeWeight_4222。ZombieBuddy 需要准许这一份 JAR 的 SHA-256。实际枪重的原生计算结果在单把枪升级达到 +5 后乘以 0.5。已强化到 +5 的枪读取原强化记录，无需再花材料。枪身和配件都计入减重，弹匣及弹药重量照常加入。减重挂件仍按自己的规则计算，扩展对计算后的枪重乘 0.5。

清除强化后，重量跟随原有枪械和配件恢复。关闭扩展并重启也会回到普通重量，同时保留 Lua 强化等级。扩展读取原强化记录，存档规则沿用主补丁。离线覆盖见本机部署回执，实际进档验收待完成。

## English

Optional Java extension. Enable SuQing's Modern Firearm Upgrade Patch and ZombieBuddy 2.3.4 before enabling SuQingMFSFirearmUpgradeWeight_4222. Approve the exact JAR SHA-256 in ZombieBuddy. The extension halves the native firearm-and-attached-parts weight at level +5. Existing level +5 guns use their saved upgrade level. Detachable magazines and ammunition contribute their usual weight. Weight charms apply their own calculation, then this extension halves the resulting firearm weight.

Clearing the upgrade restores the usual firearm weight. Disabling the extension and restarting restores ordinary weight and keeps the Lua upgrade level. The extension reads the existing upgrade record and uses the base patch's save format. The local deployment receipt covers offline verification. In-game acceptance is pending.
