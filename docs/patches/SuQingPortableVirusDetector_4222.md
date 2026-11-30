# 蘇清的便携病毒侦测器 | SuQing’s Portable Virus Detector

**0.2.0 · 2026-11-30**

旧 MFS 雷达可保存开关、位置与探测记录。同类独立腕表雷达请择一使用 适用范围与依赖按本版 mod.info。游戏内验收按各项记录。

The legacy MFS detector saves its switch, window position and observations. Choose one radar when using the standalone wrist radar See the current mod.info for prerequisites and supported builds. Gameplay checks are tracked per feature.


## 简体中文

0.2.0 适用 B42.22.2 单人档。Mod ID 为 `SuQingPortableVirusDetector_4222`，依赖现代枪械系统 `ModernFirearmsSystem`。

1. 随身携带一块电子腕表、一把可用的螺丝刀和一个 MFS 病毒侦测器 `Gunpart.HeartbeatSensorPlus`。
2. 右键电子表，选择 **安装病毒侦测器**。完成时消耗侦测器，保留原表和工具。已装好的旧表可直接使用，换手腕后仍保留安装状态。
3. 右键已装好的表选择 **开启雷达** 或 **关闭雷达**。角色记住使用的表、开关和雷达窗口拖动后的位置。保存重进会恢复上次设置。旧版首次升级时默认关闭。手表放进外部容器或角色死亡时自动关闭。

雷达每半秒扫描水平距离小于 50 格的已加载活僵尸。正上方是北，中央白色十字是你，圆环从内到外为 10、25、50 格。金框标最近的目标，下方显示水平直线距离、八方向和楼层差。将鼠标停在其他点上，浅蓝框和读数会切换到指向的目标。蓝点在楼上，红点在同层，青点在楼下。角色的电子表时间、闹钟及枪载雷达单独工作。

从升级后的首次进档开始，每次记录该角色的进档格坐标 X、Y、Z 和当时的开启状态，随角色正常存档。窗口底部默认显示本次记录，可用两侧箭头翻看历次记录。进档后的开关操作决定下次重进时的状态，历史记录保留入场时的值。

游戏内验收可拖动已开启的窗口后保存重进，检查自动恢复、位置及最新进档记录。将鼠标移到不同楼层的目标上查看读数，再关闭雷达后保存重进，确认保持关闭。

## English

Version 0.2.0 supports single-player Build 42.22.2. Mod ID `SuQingPortableVirusDetector_4222`. Requires `ModernFirearmsSystem`.

1. Carry a digital wristwatch, a working screwdriver and an MFS Virus Detector (`Gunpart.HeartbeatSensorPlus`).
2. Right-click the watch and choose **Install virus detector**. The action consumes the detector and retains the original watch and tool. Existing installations and wrist changes retain the upgrade.
3. Right-click the fitted watch to turn the radar on or off. Your character remembers the selected watch, switch and dragged panel position across saves. The first load after upgrading from 0.1.0 starts off. Moving the watch to external storage or dying turns it off.

The radar scans loaded living zombies within a horizontal distance of less than 50 tiles every half second. North is up. The white cross marks you. The rings mark 10, 25 and 50 tiles. A gold outline highlights the nearest contact. Its readout shows straight-line horizontal distance, compass bearing and floor offset. Hover over another contact to see its cyan outline and readout. Blue contacts are above you, red are on your floor, and cyan are below. The clock, alarms and gun-mounted radar retain their own controls.

Beginning with the first load after the upgrade, each entry records your character’s tile coordinates (X, Y, Z) and the radar state at entry. These records are saved with the character. The bottom row opens at the latest entry. Use the arrows to browse earlier ones. Toggling the radar sets your preference for the next load and preserves the state recorded on arrival.

For an in-game check, drag the active radar, save and reload. Check the restored panel position, switch and latest entry. Hover over contacts on different floors to inspect their readouts. Turn the radar off, save and reload again to confirm the off state.
