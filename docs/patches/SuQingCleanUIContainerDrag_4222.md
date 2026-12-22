# 蘇清的 CleanUI 容器拖动排序修复 / SuQing's CleanUI Container Drag Fix

## B42.23.0 · 2026-12-23

SuQingCleanUIContainerDrag_4222 · 1.0.4 · [创意工坊 / Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3832223928)

按侧栏滚动距离校正容器按钮的插入位置。

Account for sidebar scrolling when reordering container buttons.

## 历史说明 / Earlier notes

**1.0.2 · 2026-11-30**

CleanUI 2.10.8 侧栏滚动后拖排 适用范围与依赖按本版 mod.info。游戏内验收按各项记录。

Container reordering after scrolling in CleanUI 2.10.8 See the current mod.info for prerequisites and supported builds. Gameplay checks are tracked per feature.


## 简体中文

`SuQingCleanUIContainerDrag_4222` 1.0.2 适配 B42.22.2 单人的 CleanUI 2.10.6、2.10.7 和 2.10.8（工坊 3437629766）。CleanUI 侧栏滚动后，拖动中的容器按钮按侧栏内容坐标定位，拖放位置由原来的排序逻辑计算。

进档后把容器侧栏滚到能看见底部的行李袋，将行李袋拖到上方可见的两个容器之间后松开。核对插入位置，保存重进确认排序。CleanUI 2.10.8 的拖动脚本、物品栏页面和侧栏滚动脚本与 2.10.7 的 Steam 清单哈希一致。离线回归通过 84 条断言，覆盖未滚动、滚动后的单列和双列、越界、松手提交，以及重复启动。未知版本或拖动函数来源不符时跳过修复。游戏内验收待完成。停用补丁可回退坐标修复。

## English

`SuQingCleanUIContainerDrag_4222` 1.0.2 targets CleanUI 2.10.6, 2.10.7 and 2.10.8 (Workshop 3437629766) on B42.22.2 single-player. It positions the dragged container button in the sidebar's scrolled content coordinates and delegates the drop order to CleanUI.

Scroll the sidebar to a lower container, drag it between two visible containers above it, and release. Check the insertion point and the saved order after reloading. The drag-sort, inventory page and scrollbar scripts match the 2.10.7 Steam manifest hashes. The 2.10.8 offline suite passed 84 assertions covering unscrolled and scrolled layouts, one or two columns, movement beyond the sidebar, drop commits and repeated startup. The patch skips unknown versions or unexpected sources for the drag function. Gameplay verification is pending. Disable the patch to revert the coordinate fix.
