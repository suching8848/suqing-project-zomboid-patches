# 蘇清的等距投掷预览

**0.1.1 · 2026-11-30**

在等距视角瞄准手投物时，标出预计落点和爆炸、火焰或烟雾覆盖。适用 B42.22.2 单人。 适用范围与依赖按本版 mod.info。游戏内验收按各项记录。

Shows predicted landing tiles and blast, fire or smoke coverage when aiming hand-thrown items in isometric view. Build 42.22.2 single-player. See the current mod.info for prerequisites and supported builds. Gameplay checks are tracked per feature.


适用 Project Zomboid B42.22.2 单人、键鼠和等距视角。Mod ID 为 `SuQingIsometricThrowPreview_4222`，版本 0.1.1，依赖 Modern Firearms System。启用简陋装备（SuPrimitiveEquipment）时自动适配手投武器和两种石弹。

- 原版和 MFS 手投物瞄准时，**绿格**标出预计落点或引爆格，**红格**标出与预计落点不同的瞄准格。超出射程或遇到墙体时，可以同时看见两个位置。
- **黄格**显示预计中心周围的爆炸、燃烧和烟雾覆盖，使用物品作用半径和原版的同层、墙体、关门视线筛选。火焰实际点燃仍由原版判定。投掷武器及纯噪音物品只显示落点。
- 预览按当前物品、玩家位置、地面瞄准格和静态障碍计算。鼠标挑中的人物或物件、移动中的僵尸或车辆、瞄准后开关门及引信到时前的变化都可能改变实际落点。定时、遥控和感应变体沿用自己的触发条件。
- 补丁替换 MFS 的等距预览绘制。扣除物品、原版碰撞和爆炸、简陋装备武器命中后的回收均由现有系统处理。Viewpoint 第一／第三人称以及 MFS 40 毫米发射器继续使用各自入口。

实机可在隔离档用原版管状炸弹、MARK-III、MARK-II、原版烟雾弹和简陋装备投掷刀比较。先在同层空地移动瞄准格，再隔着墙或关门重复。检查被限制时的红绿两格、实际落点和黄格的位置，并切换到 Viewpoint 的两个 3D 视角确认等距预览已离开。

0.1.1 在进档后安装预览，等 MFS 的投掷游标加载完成。日志出现 `[SQThrowPreview] 0.1.1 installed MFS isometric cursor` 即表示预览挂钩已安装。

## SuQing's Isometric Throw Preview

For Project Zomboid B42.22.2 single-player with keyboard and mouse in isometric view. Mod ID `SuQingIsometricThrowPreview_4222`, version 0.1.1. Requires Modern Firearms System. The Primitive Equipment adapter is active when that mod is loaded.

- **Green** marks the predicted landing or detonation tile. **Red** marks the requested tile when it differs from the prediction.
- **Yellow** shows blast, fire and smoke coverage around the predicted tile using item effect ranges, the native same-floor circle and the game's wall and closed-door filtering. The game still decides which tiles catch fire. Thrown weapons and noise-only items show a landing tile.
- The estimate uses the current item, the player's position, the ground aim tile and static obstacles. Object picking and moving entities can change the real outcome. Timed, remote and sensor devices keep their original triggers.
- The patch replaces MFS's isometric preview. Existing throw, impact, inventory and pickup behavior remains in effect. Viewpoint's 3D modes and the MFS 40 mm launcher keep their own entry points.

For an in-game check, compare a pipe bomb, both MARK grenades, a smoke bomb and a Primitive Equipment throwing knife on open ground and across a wall or closed door. Switch to Viewpoint's first- and third-person modes to check the view transition.

Version 0.1.1 installs the preview after entering the save and loading the MFS throw cursor. The patch writes `[SQThrowPreview] 0.1.1 installed MFS isometric cursor` to the game log when the hook is installed.
