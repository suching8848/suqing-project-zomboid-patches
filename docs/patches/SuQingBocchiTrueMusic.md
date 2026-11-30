# 蘇清的《孤独摇滚！》曲包 / SuQing's Kessoku Band Music Pack

`SuQingBocchiTrueMusic` · `1.0.0-rc.1` · Project Zomboid B42.22.2 单人 / single-player

## 中文

为 True Music B42 和「蘇清的音乐专辑」增加结束乐队的 8 套专辑及合辑、43 个专辑曲目位置和 8 个单曲。磁带和黑胶均可用。原来的 A/B 面按曲序接在一张歌单内，包含伴奏版和两段广播剧。专辑用现有设备界面选曲、顺播、循环或随机播放。耳机沿用现有的本地私密播放。物品图标采用上游可用的封面缩略图。CD、实体翻面和可开合封套需要对应的玩法支持。

在单人档中启用 `truemusic` 和 `SuQingMusicCollections` 后，可追加此曲包。连续曲目与物品回读使用本机安装的音乐专辑 `1.1.1-rc.1` 验证。专辑走音乐专辑现有掉落规则。8 个单曲进入音乐商店、唱片箱和部分练团或车载容器，每个容器的同种介质分摊一份掉落权重。掉落从新生成的容器开始。停用前先取出播放器中的本曲包物品。已生成的曲包物品依赖本扩展读回。

首次进档验收时，用随身听试听《结束乐队》专辑，选第 7 首并切到第 8 首。退带再插回后检查曲序和播放位置。再用唱片机试听黑胶并检查中英物品名。到尚未生成战利品的音乐区域检查掉落。游戏内验收待用户进行。

## English

Adds eight Kessoku Band releases and compilations, with 43 album track positions and eight singles, to True Music B42 and SuQing Music Collections. Both cassettes and vinyl are available. Side A flows into side B in the original order, including the instrumental and drama tracks. Use the existing device playlist to select tracks or play in sequence, on repeat or on shuffle. Headphones use private playback. The items use available thumbnails from the source pack. CD playback, manual side flipping and openable cases require their corresponding features.

Enable the add-on after `truemusic` and `SuQingMusicCollections` in a single-player save. Offline checks use the local Music Collections `1.1.1-rc.1`. Albums use the existing album loot rules. The eight singles share one loot weight per medium in the designated music-store, crate, band-practice or vehicle pools. Previously generated containers are unaffected. Eject this pack's media before removing the add-on. Existing media from the pack require it when a save is loaded.

In game, try the Kessoku Band album in a Walkman, select track seven and advance to track eight. Eject and reinsert the cassette to confirm the current track and playlist. Try a vinyl album in a record player and check the localized names. Check for the new media in an area with freshly generated loot. In-game acceptance is pending.

## 本机构建 / Local build

安装 Python `soundfile`。从补丁仓库运行，将输出放在仓库以外的新目录。用 `--source` 指向其他 Steam 库下的 `NM_KessokuBand` 模组目录。验证采用工坊 3781163661 的 `9145492817597120065`，曲表结构变动时先复核内容。

Install Python `soundfile`. Run from the patch repository and use a new output folder outside the repository. Pass `--source` for an `NM_KessokuBand` mod folder in another Steam library. The build was verified against Workshop item 3781163661, installed manifest `9145492817597120065`. Review any changed track layout before rebuilding.

```powershell
python tools/build_bocchi_true_music.py --source PATH_TO_NM_KESSOKUBAND --template src/SuQingBocchiTrueMusic --output OUTPUT
```

构建输入来自 Sneawy 的本机工坊曲包。Lua 只提取曲序和资源路径，生成的本地包复制所需音源与图标。源码仓库仅保存扩展逻辑和构建代码。

The builder reads the track data and asset paths in Sneawy's installed Workshop pack, then copies the required audio and icons into the local output. The source repository stores the add-on logic and builder. [Source Workshop pack](https://steamcommunity.com/sharedfiles/filedetails/?id=3781163661)


本地构建时用 `--source` 指定 `NM_KessokuBand` 目录，用 `--output` 指定新的输出目录。

For a local build, pass the installed `NM_KessokuBand` directory with `--source` and a new destination with `--output`.
