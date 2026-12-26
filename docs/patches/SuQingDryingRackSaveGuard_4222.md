# 蘇清的晾晒架存档保护 / SuQing's Drying Rack Save Guard

## B42.23.0 · 2026-12-26

SuQingDryingRackSaveGuard_4222 · 0.2.2 · [创意工坊 / Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3832223928)

晾晒架保护适配 PZO 427c0395-dirty，日志显示实际通过检查的版本。

Rack protection supports PZO 427c0395-dirty and logs the build it actually checked.

单人 / Single-player · ZombieBuddy 2.3.4 · PZO 427c0395-dirty

## 历史说明 / Earlier notes

## B42.23.0 · 2026-12-23

SuQingDryingRackSaveGuard_4222 · 0.2.2 · [创意工坊 / Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3832223928)

晾晒架存档保护需要 ZombieBuddy 2.3.4 和 PZO c6429016-dirty。

Rack save protection requires ZombieBuddy 2.3.4 and PZO c6429016-dirty.

## 历史说明 / Earlier notes

**0.1.0-rc.2 · 2026-11-30**

为原版小、中、大皮革晾晒架保留恢复记录。适用单人 B42.22.2 与 PZ Optimization fad57862。 适用范围与依赖按本版 mod.info。游戏内验收按各项记录。

Keeps a recovery journal for the three vanilla leather drying racks. Single-player B42.22.2 with PZ Optimization fad57862. See the current mod.info for prerequisites and supported builds. Gameplay checks are tracked per feature.


蘇清的晾晒架存档保护 0.1.0-rc.2
SuQing's Drying Rack Save Guard 0.1.0-rc.2

适用单人 B42.22.2（3d39148846），PZ Optimization fad57862，ZombieBuddy 2.3.4。
模组 ID 为 SuQingDryingRackSaveGuard_4222。需要通过 ZombieBuddy 的本地 JAR 精确哈希批准。
可以与 SuQingLeatherRackSpeed_4222 同时使用。

补丁在健康的皮革晾晒架开始移出区块时保留原生组件数据，也记录正常区块保存时内嵌的架子数据。记录分别保存在该世界的 suqing-rack-save-guard 目录。
.candidate 为捕获记录。只有磁盘上的区块和实体文件读回匹配时，才更新同一位置和保存形式的 .verified 记录。
卸载记录要求同一架子坐标、实体 ID、脚本和组件字节，以及区块的实体引用一致。内嵌记录要求区块的原生序列化哈希一致，并确认实体文件没有该架子的残留记录。
记录可能对应旧进度。取走或拆除架子后也可能留有旧记录，人工恢复前要核对当下物品归属。候选文件不能当作已核对的数据。
如果架子数据在安装前已丢失，要用安装前的完整备份另行恢复。已有架子缺组件时可查看控制台的 unresolved 通知。
日志由独立后台线程写入。游戏异常退出前如果后台还来不及写入，最新一次捕获可能只有更早的恢复点。保留独立存档备份。

隔离档验证请分别测试三种晾晒架，放入湿皮，开车离开加载范围再返回，从菜单退档后重进，再检查物品数量、皮革状态和加速进度。取走皮革后重复一次，核对没有重复的物品。
停用时从该档启用列表移除本模组。世界里的 sidecar 目录可随备份保留。
测试实体为小型皮革晾晒架 Base.DryingRackSmall、中型皮革晾晒架 Base.DryingRackMedium、大型皮革晾晒架 Base.DryingRackLarge。三种均从原版建造菜单建造。

Requires single-player B42.22.2 (3d39148846), PZO fad57862 and ZombieBuddy 2.3.4 with approval for the exact local JAR hash. Can run alongside SuQingLeatherRackSpeed_4222.
The active rack is captured before offload and when its normal chunk object is serialized. The save-local journal stores .candidate records and updates .verified records only after reading back the relevant native files. Inspect identity, inventory ownership and snapshot time before a manual recovery. Old records can remain after removing contents or dismantling a rack. Disable this mod in the save's mod list. The journal directory may be retained in backups.
