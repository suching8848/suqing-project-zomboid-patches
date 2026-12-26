# 蘇清的物品详情提示修复 / SuQing's More Item Information Tooltip Fix

## B42.23.0 · 2026-12-26

SuQingMoreItemInfoText_4222 · 1.2.2 · 仅提供部分源码 / Partial source only

修复星河与枪械配件详情合并时提示框持续上移的问题。需用本地 More Item Information 原件重建。

Prevents tooltip drift when XingHe and weapon attachment details appear together. Rebuild with a local copy of More Item Information.

[本地重建 / Rebuild locally](../../tools/build_more_item_tooltip_4223.py) · [SHA-256](../../publishing/source-only-42.23.0.json)

~~~shell
python tools/build_more_item_tooltip_4223.py <input.lua> <output.lua>
~~~

## 历史说明 / Earlier notes

## B42.23.0 · 2026-12-23

SuQingMoreItemInfoText_4222 · 1.2.1 · 仅提供部分源码 / Partial source only

适配星河属性和套装效果的合并绘制。使用本机 More Item Information 原件生成 ItemInfo.lua。

Display XingHe attributes and set effects together. Rebuild ItemInfo.lua from a local copy of More Item Information.

[本地重建工具 / Local build tool](../../tools/build_more_item_tooltip_4223.py) · [输入和输出校验 / Input and output hashes](../../publishing/source-only-42.23.0.json)

~~~shell
python tools/build_more_item_tooltip_4223.py <input.lua> <output.lua>
~~~

## 历史说明 / Earlier notes

SuQingMoreItemInfoText_4222 · 1.0.0 · Build 42.22.2 单人 / Single-player

## 中文

同时使用 More Item Information 和 XingHe 物品详情模组时，共用的物品详情数据可能包含数字。原 More Item Information 在测量和绘制提示文字时把数字传给 Java String 参数，触发 ItemInfo.lua:769 报错。补丁在 More Item Information 的提示绘制阶段将标签和值转换成文字，沿用原数据、提示布局和模组间调用链。

启用前置 MoreItemInformation，将补丁排在其后。重启读档后，将鼠标停在原来报错的物品上，检查提示详情是否正常显示，游戏日志是否停止出现对应错误。停用补丁并重启即可回退。

## English

More Item Information can receive numeric tooltip values through the shared item details table used by XingHe Item and Weapon Details. Its renderer passed them as Java String arguments, producing the error at ItemInfo.lua:769. The patch converts labels and values to text at the render boundary while preserving shared data, layout rules and the existing render chain.

Load the patch after MoreItemInformation. Restart and open the save, then hover the item that previously failed and check that its tooltip displays without the matching error. Disable the patch and restart to roll back.

## 上游与重建 / Upstream and rebuild

- [More Item Information](https://steamcommunity.com/sharedfiles/filedetails/?id=3494474677) 1.3.9, branch 42.13.0, Workshop manifest 4723111090488727039.
- media/lua/client/ItemInfo.lua SHA-256 4f23f4fbc23adcd6499343da937c74a5e2546b90010fa9e34847f89cdb425555.
- Rebuild the local override from the pinned original and patches/SuQingMoreItemInfoText_4222/42/media/lua/client/ItemInfo.lua.patch. Review the diff against the updated upstream file before enabling any rebuilt version.
