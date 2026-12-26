# SuQing’s Project Zomboid Patch Collection / 蘇清的僵尸毁灭工程补丁合集

[简体中文](README.md) · [English](README.en.md)

## B42.23.0 · 2026-12-26

[2026.12.26-86](https://steamcommunity.com/sharedfiles/filedetails/?id=3832223928) · [Release checks](publishing/42.23.0-3832223928.json)

Six updates. GFL2 0.8.8 stacks attachment bonuses with calibration and upgrades. Fixes recursive checks on 0.8.7 and adds Guerno and Njord support. Caffeine pills no longer qualify for New Music disassembly. Toy fluid tooltips now support 1.9.1. Single-player transfer, rack protection and gun refresh components support PZO 427c0395-dirty and ZombieBuddy 2.3.4. Review and reapprove the updated JARs.

| Mod ID | Version | Changes |
| --- | --- | --- |
| [SuQingMFSFirearmUpgrade_4221](docs/patches/SuQingMFSFirearmUpgrade_4221.md) | 0.14.3 | Prevents recursive attachment checks with GFL2 0.8.7. The matching Java refresh bridge preserves upgrades and calibration after GFL2 0.8.8 recalculates stats, including when functional attachments are removed. |
| [SuQingGFL2MFSParts_4222](docs/patches/SuQingGFL2MFSParts_4222.md) | 0.1.2 | Adds MFS attachment support to GFL2.Guerno and GFL2.Njord while keeping the original weapon models. |
| [SuQingRecipeInputGuard_4221](docs/patches/SuQingRecipeInputGuard_4221.md) | 1.1.0 | Excludes caffeine pills from New Music device disassembly. Retains the Sapph strawberry recipe fix. |
| [SuQingToyFluidTooltip_4223](docs/patches/SuQingToyFluidTooltip_4223.md) | 1.0.2 | Fixes fluid tooltips in My So-Called Toy 1.8.2, 1.9.0 and 1.9.1 and preserves model kit progress. Load immediately before P4MySoCalledToy. |
| [Codex_InventoryTransferPerformance_4221](docs/patches/Codex_InventoryTransferPerformance_4221.md) | 1.3.0 | Optional Java acceleration supports PZO 427c0395-dirty without changing transfer rules. |
| [SuQingDryingRackSaveGuard_4222](docs/patches/SuQingDryingRackSaveGuard_4222.md) | 0.2.2 | Rack protection supports PZO 427c0395-dirty and logs the build it actually checked. |

### GitHub source only

The two updates below cover published source files and build tools only. The Workshop collection still contains 75 modules.

- [CodexPZOptimization_CN_4221](docs/patches/CodexPZOptimization_CN_4221.md) · 1.4.14 · Updates Simplified Chinese settings for PZO 427c0395-dirty, including pathfinding response and Linux lighting memory options. Only the translation helper is included. Install PZO separately.
- [SuQingMoreItemInfoText_4222](docs/patches/SuQingMoreItemInfoText_4222.md) · 1.2.2 · Prevents tooltip drift when XingHe and weapon attachment details appear together. Rebuild with a local copy of More Item Information.

Offline checks passed. All 869 files matched the anonymous Steam download. In-game testing is pending.

## Earlier releases and usage notes

## B42.23.0 · 2026-12-23

[2026.12.23-85](https://steamcommunity.com/sharedfiles/filedetails/?id=3832223928) · [Release checks](publishing/42.23.0-3832223928.json)

Eight compatibility updates. CleanUI 2.11.0 keeps inventory selections and handles mixed stacks, scrolled container lists and batch transfers. Transfer, rack protection and MFS upgrade refresh support PZO c6429016-dirty. Aim and simulation support the Viewpoint 0.1.7.2 hotfix (2acbefd1). Review and approve updated JARs in the loader.

| Mod ID | Version | Changes |
| --- | --- | --- |
| [SuQingUIInteractionFixes](docs/patches/SuQingUIInteractionFixes.md) | 1.0.9 | Restore visible selections and the Shift anchor when the combined inventory refreshes. |
| [SuQingLuckyStrikeMenuFix_4221](docs/patches/SuQingLuckyStrikeMenuFix_4221.md) | 0.2.2 | Keep the original actions when a stack mixes food and non-food items with the same name. |
| [SuQingCleanUIContainerDrag_4222](docs/patches/SuQingCleanUIContainerDrag_4222.md) | 1.0.4 | Account for sidebar scrolling when reordering container buttons. |
| [Codex_InventoryTransferPerformance_4221](docs/patches/Codex_InventoryTransferPerformance_4221.md) | 1.3.0 | Update batch transfers for CleanUI 2.11.0. Optional Java acceleration supports PZO c6429016-dirty. |
| [SuQingDryingRackSaveGuard_4222](docs/patches/SuQingDryingRackSaveGuard_4222.md) | 0.2.2 | Rack save protection requires ZombieBuddy 2.3.4 and PZO c6429016-dirty. |
| [SuQingMFSFirearmUpgrade_4221](docs/patches/SuQingMFSFirearmUpgrade_4221.md) | 0.14.1 | Update firearm upgrade refresh for PZO c6429016-dirty. Workshop audio is unchanged. |
| [SuQingViewpointAimEnhancement_4222](docs/patches/SuQingViewpointAimEnhancement_4222.md) | 0.1.2 | Recognize the Viewpoint 0.1.7.2 hotfix for aiming. |
| [SuQingViewpointSimulation_4222](docs/patches/SuQingViewpointSimulation_4222.md) | 0.1.2 | Recognize the Viewpoint 0.1.7.2 hotfix for simulation. |

### GitHub source only

These three projects provide original sources and build notes. The Workshop collection still contains 75 modules.

- [CodexPZOptimization_CN_4221](docs/patches/CodexPZOptimization_CN_4221.md) · 1.4.7 · Simplified Chinese settings for PZO c6429016-dirty. This source snapshot includes the translation helper only. Supply PZO separately. The upstream menu and complete mod are omitted.
- [SuQingMoreItemInfoText_4222](docs/patches/SuQingMoreItemInfoText_4222.md) · 1.2.1 · Display XingHe attributes and set effects together. Rebuild ItemInfo.lua from a local copy of More Item Information.
- [SuQingNarcoticsMoodlesCompat_4222](docs/patches/SuQingNarcoticsMoodlesCompat_4222.md) · 1.1.0 · Arrange They Knew and N&C icons below the character clock. Run the texture fix only when Moodles in Lua is enabled. Rebuild MoodlesIn.lua using the locally patched 1.0.1 input.

Offline checks passed. Every file matched the anonymous Steam download. In-game testing is pending.

## Earlier releases and usage notes

## B42.23.0 · 2026-12-20

[2026.12.20-84](https://steamcommunity.com/sharedfiles/filedetails/?id=3832223928) · [Release verification](publishing/42.23.0-3832223928.json)

Updated 14 existing modules. Updated MFS lights, sights, magazine visuals, firearm upgrades and GFL2 attachments. Revised ghillie suits, armor layers, tailoring, inventory transfers, drying rack recovery and speed settings. Added Project Iron 0.9.0 support for Chinese text and training boosts. Viewpoint aim and simulation now support 0.1.7.2. Check dependencies and reapprove changed JARs before using Java modules.

The same Workshop item has 75 optional modules. 74 ship a 42.23 branch. The legacy controller prompt fix stays on its previous branch. Check dependencies and enable only what you need.

| Mod ID | Version | Dependencies |
| --- | --- | --- |
| `Codex_MFSOpticsFix_4221` | 1.0.3 | ModernFirearmsSystem |
| `Codex_InventoryTransferPerformance_4221` | 1.3.0 | CleanUI |
| `Codex_MFS_AmmoVisual_Compat_4221` | 1.0.3 | ModernFirearmsSystem |
| `Codex_MFS_AttachedLight_Hotkey_4221` | 1.0.3 | ModernFirearmsSystem |
| `SuQingClothingSlotCompat_4222` | 1.5.0 | — |
| `SuQingDryingRackSaveGuard_4222` | 0.2.2 | ZombieBuddy, PZO b14d4982 |
| `SuQingGFL2MFSParts_4222` | 0.1.1 | ModernFirearmsSystem, GFL2Exilium |
| `SuQingLeatherRackSpeed_4222` | 1.1.0 | — |
| `SuQingMFSFirearmUpgrade_4221` | 0.14.1 | ModernFirearmsSystem, Nekomata Ridge |
| `SuQingProjectIronCN_4221` | 1.0.2-rc.5 | SweatWorkz |
| `SuQingProteinTrainingBoost` | 1.1.1-rc.5 | VanillaFoodsExpanded |
| `SuQingTailorClothingWeight_4222` | 1.2.1 | TerziMasasi |
| `SuQingViewpointAimEnhancement_4222` | 0.1.2 | Viewpoint, ZombieBuddy |
| `SuQingViewpointSimulation_4222` | 0.1.2 | Viewpoint, ZombieBuddy |

Drying rack speeds range from 1× to 10×. Defaults are 2× for leather and 1× for plants. Java modules require ZombieBuddy 2.3.4. Approve changed JARs and restart. Check the compatible build if you use PZO. Multiplayer support varies by module.

Verified the anonymous Steam download file by file. Offline checks passed. In-game testing is pending. Get the complete runtime from the Workshop. [Branch manifest](publishing/branches-42.23.0.json)

## Earlier releases and usage notes

## B42.23.0 · 2026-12-17

Workshop 2026.12.17-83 · [Verified manifest](publishing/42.23.0-3832223928.json)

[SuQing’s Pinyin Search UI Compatibility Patch](docs/patches/PinyinSearch_SafeSources_4221_LocalFix.md) 1.1.2 fixes empty crafting results when clicking an ingredient generates a query such as `!Base.WoodenBarCastMold`. Ingredient and output searches match the full ID exactly after `!`. Plain text, pinyin, partial IDs, workbench limits, categories and inventory highlights still work. For the Simplified and Traditional Chinese UI on B42.23.0. Requires `yxjs_PinYinSearch`. Supports vanilla crafting and Neat Crafting 1.7.10. Keep the existing mod ID and order, then restart the game. Offline tests passed. In-game verification is pending.

## B42.23.0 · 2026-12-15

[3832223928 · 2026.12.15-77](https://steamcommunity.com/sharedfiles/filedetails/?id=3832223928) · [SHA-256](publishing/42.23.0-3832223928.json)

Adds a 42.23.0 branch with the existing Mod IDs and keeps previous builds. Preserves the previous multiplayer fixes. Viewpoint extras remain on older builds. Java components require a compatible loader and new approval. The drying rack guard needs PZO 25212dd7. Wait for compatible upstream dependencies before using affected modules.Version selection, Lua and configuration were checked offline. In-game checks are pending.

The [branch manifest](publishing/branches-42.23.0.json) lists Workshop file hashes. Install the complete release from the original Workshop page linked above. Some assets and compiled files are distributed in the Workshop package only.

[Source-only compatibility branches](publishing/source-only-42.23.0.json) retain the previously public files. They are excluded from the Workshop package.

---

## 2026.11.30-66 · Build 42.22.2 single-player

Public release 2026.11.30-66. All 408 downloaded files matched the release package. [Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3832223928) · [Verification](publishing/verification-20261130.json)

66 independently selectable patches. This update changes 11 existing entries and adds 14. Enable each upstream prerequisite listed in its guide.

### Updated

- [[B42.21] Inventory Transfer Performance (Local)](docs/patches/Codex_InventoryTransferPerformance_4221.md) 1.2.7 · Batch inventory transfer refreshes with CleanUI 2.10.8
- [蘇清的提示框与融合物品栏修复 / SuQing's Tooltip and Proximity Selection Fixes](docs/patches/SuQingUIInteractionFixes.md) 1.0.6 · Inventory selection and Shift ranges with CleanUI 2.10.8
- [蘇清的好彩香烟菜单修复 / SuQing's Lucky Strike Menu Fix](docs/patches/SuQingLuckyStrikeMenuFix_4221.md) 0.1.1-rc.5 · Mixed cigarette stacks in the CleanUI 2.10.8 context menu
- [SuQing's CleanUI Container Drag Fix](docs/patches/SuQingCleanUIContainerDrag_4222.md) 1.0.2 · Container reordering after scrolling in CleanUI 2.10.8
- [SuQing's Modern Firearm Upgrade Patch](docs/patches/SuQingMFSFirearmUpgrade_4221.md) 0.14.0 · GFL2 firearm upgrades and nearby crafting materials. Overload audio comes from the installed Nekomata Ridge mod
- [SuQing's Live Wire × ISA Unified Grid](docs/patches/SuQingLiveWireISACompat_4221.md) 0.1.3-rc.21 · LiveWire 2.3.2 grid integration, ISA batteries and Monitor support
- [SuQing's Live Wire and Waterpipes Bridge [SP]](docs/patches/SuQingLiveWireWaterBridge.md) 0.1.1-rc.16 · Waterpipes integration for LiveWire 2.3.2
- [SuQing's LiveWire Long Cable [SP]](docs/patches/SuQingLiveWireLongCable.md) 0.1.0-rc.11 · Long cable connections in LiveWire 2.3.2
- [SuQing's Project Iron Chinese Patch](docs/patches/SuQingProjectIronCN_4221.md) 1.0.2-rc.1 · Chinese strings for the white equipment in Project Iron 0.7.0
- [SuQing's Protein Shake Training Boost [SP]](docs/patches/SuQingProteinTrainingBoost.md) 1.1.1-rc.2 · Restore training bonuses for Project Iron 0.7.0
- [SuQing's Portable Virus Detector](docs/patches/SuQingPortableVirusDetector_4222.md) 0.2.0 · The legacy MFS detector saves its switch, window position and observations. Choose one radar when using the standalone wrist radar

### Added

- [SuQing's Drying Rack Save Guard](docs/patches/SuQingDryingRackSaveGuard_4222.md) 0.1.0-rc.2
- [SuQing's GFL2 MFS Attachment Compatibility](docs/patches/SuQingGFL2MFSParts_4222.md) 0.1.0
- [SuQing's Isometric Throw Preview](docs/patches/SuQingIsometricThrowPreview_4222.md) 0.1.1
- [SuQing's Modern Firearms Ammo Box Counts](docs/patches/SuQingMFS762Box50_4222.md) 1.1.0
- [SuQing's Single-Fire Trigger](docs/patches/SuQingMFSSingleTrigger_4222.md) 1.1.0
- [SuQing's Firearm Upgrade Extension](docs/patches/SuQingMFSFirearmUpgradeWeight_4222.md) 0.1.0
- [SuQing's Energy Magazine Quick Fill](docs/patches/SuQingMFSEnergyBatteryReload_4222.md) 0.1.0
- [批量操作菜单汉化 / More Batch Operation Menus Translation](docs/patches/SuQingOpenMoreOptionsCN_4222.md) 1.0.0
- [SuQing's REAP Vambrace and Digital Watch Compatibility](docs/patches/SuQingREAPWatchCompat_4222.md) 0.1.0
- [SuQing's Clothing Weight Reduction](docs/patches/SuQingTailorClothingWeight_4222.md) 1.0.1
- [SuQing's Tailor's Bench VGE Simplified Chinese Patch](docs/patches/SuQingTailorVGE_CN_4222.md) 1.0.0
- [SuQing's Tailor's Bench Simplified Chinese Patch](docs/patches/SuQingTerziMasasiCN_4222.md) 1.0.0
- [SuQing's Koroe Headlight Compatibility](docs/patches/SuQingKoroeCapLight_4222.md) 0.1.0
- [蘇清的猫又岭挂画搬运修复 / Nekomata Ridge Poster Pickup Fix](docs/patches/SuQingNekomataPosterFix_4222.md) 0.1.0

The [vehicle radio fix](docs/patches/SuQingVehicleRadioCompat_4222.md), [clothing generators](docs/patches/SuQingTailorClothingCompat_4222.md) and [Bocchi music builder](docs/patches/SuQingBocchiTrueMusic.md) use installed upstream files for local builds. The new release has offline verification. In-game acceptance is tracked per feature.

## 2026.11.23-52

The [verified Workshop release](publishing/workshop.json) updates the existing item and includes 52 optional submods. Two of them changed in this release.

- [Attached Item Grouping and Wear Menu Fix](docs/patches/Codex_AttachedGrouping_4221.md) 1.0.0 extends its declared compatibility to Build 42.22. All three rebuilt files passed verification.
- [Modern Firearm Upgrades](docs/patches/SuQingMFSFirearmUpgrade_4221.md) 0.12.1 reduces gunshot noise by upgrade level and adds a dedicated DianLanZhuZui upgrade and energy magazine crafting. It requires Modern Firearms System and Nekomata Ridge, and uses the original overload sound from the installed Nekomata Ridge mod. Offline checks passed for Build 42.22.2 single-player. In-game audio verification is pending.

## 2026.11.21-52

Reviewed Live Wire 2.2.0 compatibility, modern firearm upgrades and a unified weapon maintenance menu.

- [SuQing's Wipe Repair](docs/patches/SuQingMeleeWeaponWipe_4222.md)
- [SuQing's Melee Upgrade](docs/patches/SuQingMeleeUpgrade_4222.md)
- [SuQing's Portable Virus Detector](docs/patches/SuQingPortableVirusDetector_4222.md)
- [SuQing's Viewpoint Aim Enhancement](docs/patches/SuQingViewpointAimEnhancement_4222.md)

## November 18 compatibility update

- CleanUI 2.10.7 updates cover bulk transfers, scrolled container dragging, proximity selection and mixed-group menus. Favourite Recipe Materials also keeps fluid and electricity tooltips working.
- Reviewed Live Wire 2.1.5 integrations cover the unified grid, Waterpipes and long-distance wiring. Mixed-grid portal charging uses the matching Portals 0.1.6-rc.11 release.
- Added individual patch sources for leather drying, fire axe condition, Modern Firearms System ammunition names and weight, KNOXWAVE, and Viewpoint's simulation rate. Backpack EX companions retain their independent mod IDs.
- The MFS auto-loader, More Item Information and N&C moodle fixes rebuild their complete runtime overrides from the locally installed upstream scripts and the diffs published here. See [third-party sources](docs/THIRD_PARTY.md). Gameplay evidence and the [verified Workshop release](publishing/workshop.json) are recorded separately.

## November 15 compatibility and gameplay changes

Includes Crowbar Prying 0.1.5, the N&C Status Panel 1.1.1 and the reviewed compatibility files used by the current single-player setup. Methadone Reset and both Live Wire bridges are optional. The welder mask fix uses a [local reconstruction](docs/patches/Codex_WeldingMaskTextureFix_4222.md).

## CleanUI 2.10.5 compatibility

Bulk Transfer Inventory Refresh 1.2.4, Tooltip and Proximity Selection 1.0.3, and Lucky Strike Menu 0.1.1-rc.2 support the reviewed CleanUI 2.10.5 branches. Offline regressions passed on B42.21.0 and B42.22.2. Gameplay verification is pending.

## 2026-11-12 Compatibility update

This update verifies 26 existing submods offline on B42.22.2 and retains their B42.21 range. Crowbar Prying Expansion 0.1.3 and Modern Firearm Upgrades 0.6.0 are optional. Vehicle prying and an earlier firearm upgrade build were tested in game. The current padlock fix, firearm maintenance and throwable recipes await gameplay retesting.

- [Crowbar Prying Expansion](docs/patches/SuQingVanillaPryUpgrade.md)
- [Modern Firearm Upgrades](docs/patches/SuQingMFSFirearmUpgrade_4221.md)

- [Lunchbox Attached Weight Fix](docs/patches/SuQingLunchboxAttachedWeight_4222.md) 0.1.0-rc.1. An optional B42.22.2 single-player patch for the Freshness Lunchbox and ZombieBuddy 2.3.4. Native weight validation passed offline. In-game testing is pending.

## November 7 patch additions

Both optional patches are version 0.1.0 for B42.21 single-player. In-game acceptance is pending. See the [verified Workshop manifest](publishing/workshop.json) for the live collection payload.

- [Lucky Strike Menu Fix](docs/patches/SuQingLuckyStrikeMenuFix_4221.md) distinguishes Chinese loose/pack names and guards mixed Lucky Strike groups in the reviewed CleanUI 2.10.4 menu. Requires CleanUI and More MRE. 22 offline scenarios and 239 assertions passed.
- [Favourite Recipe Materials Fix](docs/patches/SuQingFavouriteRecipeMaterials_4221.md) restores the stock green badge and hover hint for materials used by custom-module favourites. Has no hard prerequisites. Stock and current PZO Kahlua each passed 7 scenarios and 46 assertions.

## November 6 publication status

The source snapshot had 40 entries: 32 optional collection submods were submitted and verified public, with 3 separate EX companions and 5 redistribution holds. The old 25-entry manifest is preserved in publishing/history; candidate-20261106.json remains pre-upload selection evidence, while publishing/workshop.json records the verified online item. Four new main mods are verified private uploaded candidates. Ordinary Containers 1.0.3 was uploaded to its existing item and verified public. See [publication status](publishing/release-status-20261106.json); source/upload status does not establish gameplay acceptance.

The 2026-11-03 release snapshot contains **33 independent Mod IDs** maintained by SuQing for **Project Zomboid Build 42.21 single-player**: compatibility fixes, Chinese translations, menu and performance improvements, drug-status UI and small extensions. Select individual entries; this is not one combined mod that requires everything to be enabled.

[Fourteen source repositories and 53 Mod IDs](docs/project-index.md) · [Single-player enabled snapshot from 2026-11-02 01:10 UTC+08:00](docs/current-single-player-modlist.md) · [Author’s Steam collection](https://steamcommunity.com/sharedfiles/filedetails/?id=3823981387)

See [source scope and personal deployment](docs/project-index.md). The user authorized this unified Git/Steam update on 2026-11-03; working personal combinations may retain their existing versions. Music and Chum still await in-game acceptance. Personal Weight Training 0.3.1 was reported normal, while source 0.3.2 artwork awaits visual acceptance. Uploads and source synchronization do not establish gameplay acceptance.

## Source additions from 2026-11-04 now in the public 32-entry item

These entries are now registered in source/rebuild manifests and the public November 6 32-entry item. The 33-entry count and November 3 notes below remain historical snapshots. Consult the project index for all 53 current Mod IDs and separate online/personal states.

| Local addition | Mod ID | Validation boundary |
| --- | --- | --- |
| [Viewpoint Legacy Prompt Fix](docs/patches/Codex_ViewpointLegacyPromptFix_4221.md) | `Codex_ViewpointLegacyPromptFix_4221` | Requires `ProjectViewpointQOLLegacy0.1.6`; 19 original-game Kahlua offline behavior checks passed; in-game acceptance pending |
| [Brewing Skill Books 50x](docs/patches/Codex_ChinaBrewingBooks50_4221.md) | `Codex_ChinaBrewingBooks50_4221` | Requires `Chinesecuisine4213`; v0.1.1: 23 scenarios / 808 offline assertions passed; fixes the Script.Item exclusive-upper-bound check; restore original multipliers and save before disabling; in-game acceptance pending |

## Main mods and conditional patches

**Choose the main project first, then the patches needed for your scenario.** A conditional requirement applies to that combination only. Declared `require` entries are prerequisites; `loadModAfter` entries describe ordering and are not automatically mandatory dependencies.

| Main project or scenario | Relationship |
| --- | --- |
| [Ordinary Container Upgrades](https://github.com/suching8848/suqing-container-upgrade) | Basic operation does not require this collection. The live release is1.0.1; local source/personal1.0.3 is deployed and adds ordinary five-tier Freshness Lunchbox support. Four earlier ordinary IDs are integrated since1.0.1. The legacy ordinary registrar retains its version gate; the independent HavenFall EX bridge still applies, so do not disable the whole patch |
| [Backpack EX](https://github.com/suching8848/suqing-backpack-super-upgrade) with Nekomata Ridge | Use `CodexNekomataEXCompat_4221` for the audited capacity-wrapper bridge. Adding Nekomata EX recipes also requires `CodexNekomataEXUpgrade_4221`, which declares the bridge, Nekomata Ridge and EX as prerequisites |
| EX with HavenFall large backpacks | Requires `Codex_SuQingWearableCompat_4221` for this integration. It declares ordinary upgrades, EX and HavenFall. Its EX bridge is separate from the old ordinary-registration adapter; do not omit dependencies or force it into an automatic-container setup |
| [Automatic Container Upgrades — Experimental](https://github.com/suching8848/suqing-container-auto-upgrade) | An alternative to ordinary upgrades, not a companion to enable alongside them. Not enabled in the current main save |
| MFS and [Firearm Weight Charms](https://github.com/suching8848/suqing-modern-firearms-weight-charms) | Charms require MFS only. Optics, ammo visuals and flashlight-hotkey patches address separate issues. [Fixed Buyback](https://github.com/suching8848/suqing-mfs-fixed-buyback) is also independent; these are not universal charm requirements |
| N&C’s Narcotics | The translation and status panel require the original mod and are optional features. The read-only panel is not the drug system itself |
| XFACTION Dynamic Traits | Translation and record protection target the original. Character Menu Tweaks additionally declares the XFACTION translation as a requirement |
| [Irrigation Care](https://github.com/suching8848/suqing-sprinkler-fertilizer) and Batch Farming | Irrigation Care requires Water Pipes. The collection’s menu filter targets `vac_batch_farming` and is not required by Irrigation Care |
| [Refrigeration Upgrades](https://github.com/suching8848/suqing-refrigeration-upgrade) | No collection patch is mandatory. Original item providers supply the wearable containers; consult that project for special-conversion validation |
| PZ Optimization translation | Requires the matching external engine/UI revision 154126d0 despite having no declared Mod-ID prerequisite. Review and disable the overlay before replacing or removing the engine patch |
| Chemical independent compatibility build | Reconstruction needs the audited original resources. Those third-party assets are not redistributed in Git. Keep the original C.B.R.T. Chemical disabled when using the independent build, as its page explains |

Each entry documents its Mod ID, original `require`, load relationships, behavior and validation limits. Preserve unrelated existing order, satisfy the selected entries’ prerequisites and do not enable or reorder the collection wholesale.

## Build installable files

The repository stores custom source, necessary differences, attribution and exact hashes. Projects containing full upstream vehicle/UI overlays, artwork or stim fallback references are reconstructed from audited locally installed originals rather than bundling unexplained third-party packages.

Requires **Python 3.10+**. The tool reads sources and builds into a new isolated directory; it does not subscribe, download, deploy, launch the game or edit saves.

Build one entry that does not need external reconstruction sources:

```powershell
python tools/rebuild.py --mod-id Codex_MFSOpticsFix_4221 --output ../suqing-selected-patches
```

Check and build all registered entries (the 33-entry release snapshot plus the local additions above). Replace the example Steam-library paths with your own. The output directory must not already exist:

```powershell
python tools/rebuild.py --check --workshop-root "D:/SteamLibrary/steamapps/workshop/content/108600" --game-root "D:/SteamLibrary/steamapps/common/ProjectZomboid"
python tools/rebuild.py --output ../suqing-patches-built --workshop-root "D:/SteamLibrary/steamapps/workshop/content/108600" --game-root "D:/SteamLibrary/steamapps/common/ProjectZomboid"
```

Repeat `--mod-id` to select several entries. The tool pins every source and output by SHA-256. A different source version fails explicitly without fuzzy patching; do not bypass verification to force a build.

After success, each child folder in the output is an independent installable mod. Exit the game normally, copy only the required complete folders to your `Zomboid/mods`, retain version and `common` directories, install original prerequisites and enable selected IDs. Do not install the entire repository, `src` or `patches` as one mod, and do not keep duplicate sources for the same Mod ID.

## Index of 33 patches

| 中英名称 / Bilingual name | Mod ID | 声明前置 / Declared requirements |
| --- | --- | --- |
| [蘇清的洗衣皂中文文本修复补丁 / SuQing’s Washing Soap Chinese Text Fix Patch](docs/patches/Codex_AmmoBox_CN_TextFix_4221.md) | `Codex_AmmoBox_CN_TextFix_4221` | `B42ModTrans_CN` |
| [蘇清的挂点物品分组与穿戴菜单修复补丁 / SuQing’s Attached Item Grouping and Wear Menu Fix Patch](docs/patches/Codex_AttachedGrouping_4221.md) | `Codex_AttachedGrouping_4221` | `CleanUI` |
| [蘇清的房车手套箱容器兼容补丁 / SuQing’s Campers Glovebox Compatibility Patch](docs/patches/Codex_Campers_Glovebox_4221.md) | `Codex_Campers_Glovebox_4221` | `KI5campers` |
| [蘇清的中华菜与N&C种子提示兼容补丁 / SuQing’s Chinese Cuisine and N&C Seed Tooltips Patch](docs/patches/Codex_ChineseCrop_Tooltip_4221.md) | `Codex_ChineseCrop_Tooltip_4221` | `Chinesecuisine4213`, `MoreItemInformation` |
| [蘇清的Fashionoid储液提示兼容补丁 / SuQing’s Fashionoid Fluid Tooltip Compatibility Patch](docs/patches/Codex_FashionoidFluidTooltip_4221.md) | `Codex_FashionoidFluidTooltip_4221` | `Fashionoid42` |
| [蘇清的MFS瞄具标签修复补丁 / SuQing’s MFS Optics Tag Fix Patch](docs/patches/Codex_MFSOpticsFix_4221.md) | `Codex_MFSOpticsFix_4221` | `ModernFirearmsSystem` |
| [蘇清的Mustang引擎盖配方输入保护补丁 / SuQing’s Mustang Hood Recipe Guard Patch](docs/patches/Codex_MustangRecipeGuard_4221.md) | `Codex_MustangRecipeGuard_4221` | `ATA_Mustang` |
| [蘇清的N&C药物状态面板补丁 / SuQing’s N&C Drug Status Panel Patch](docs/patches/Codex_NarcoticsStatus_4221.md) | `Codex_NarcoticsStatus_4221` | `N&CsNarcotics` |
| [蘇清的针剂减重与肾上腺素笔兼容补丁 / SuQing’s Stim Weight and Adrenapen Compatibility Patch](docs/patches/Codex_StimCompatibility_4221.md) | `Codex_StimCompatibility_4221` | `TarkovCombatStims`, `AdrenalineShot` |
| [蘇清的旧普通容器桥接与HavenFall EX兼容补丁 / SuQing’s Legacy Container Bridge and HavenFall EX Compatibility Patch](docs/patches/Codex_SuQingWearableCompat_4221.md) | `Codex_SuQingWearableCompat_4221` | `SuQingContainerUpgrade_4221`, `ExSuQingBackpackSuperUpgrade_4221`, `HavenFall` |
| [蘇清的XFACTION进度记录保护补丁 / SuQing’s XFACTION Progress Record Guard Patch](docs/patches/Codex_XFDynamicRecordGuard_4221.md) | `Codex_XFDynamicRecordGuard_4221` | `XFACTION_DynamicTraits` |
| [蘇清的Chemical独立兼容构建补丁 / SuQing’s Chemical Independent Compatibility Build Patch](docs/patches/CodexCBRTIndependent_4221.md) | `CodexCBRTIndependent_4221` | 未声明 Mod ID；另看外部构建/引擎要求 / None declared; see external build/engine requirements |
| [蘇清的人物菜单调整补丁 / SuQing’s Character Menu Tweaks Patch](docs/patches/CodexCharacterMenuTweaks_4221.md) | `CodexCharacterMenuTweaks_4221` | `XFACTION_DynamicTraits`, `CodexXFACTION_CN_4221` |
| [蘇清的N&C中文补丁 / SuQing’s N&C Chinese Translation Patch](docs/patches/CodexNarcotics_CN_4221.md) | `CodexNarcotics_CN_4221` | `N&CsNarcotics` |
| [蘇清的猫又岭与EX兼容桥接补丁 / SuQing’s Nekomata Ridge and EX Compatibility Patch](docs/patches/CodexNekomataEXCompat_4221.md) | `CodexNekomataEXCompat_4221` | `Nekomata Ridge`, `ExSuQingBackpackSuperUpgrade_4221` |
| [蘇清的猫猫背包EX升级扩展补丁 / SuQing’s Nekomata Backpack EX Upgrade Extension Patch](docs/patches/CodexNekomataEXUpgrade_4221.md) | `CodexNekomataEXUpgrade_4221` | `CodexNekomataEXCompat_4221`, `Nekomata Ridge`, `ExSuQingBackpackSuperUpgrade_4221` |
| [蘇清的PZ Optimization设置汉化补丁 / SuQing’s PZ Optimization Chinese Settings Patch](docs/patches/CodexPZOptimization_CN_4221.md) | `CodexPZOptimization_CN_4221` | 未声明 Mod ID；另看外部构建/引擎要求 / None declared; see external build/engine requirements |
| [蘇清的True 3D Items百分号提示修复补丁 / SuQing’s True 3D Items Percent Tooltip Fix Patch](docs/patches/CodexTranslatorPercentFix_4221.md) | `CodexTranslatorPercentFix_4221` | `ProjectFullHD` |
| [蘇清的XFACTION动态特性汉化补丁 / SuQing’s XFACTION Dynamic Traits Chinese Translation Patch](docs/patches/CodexXFACTION_CN_4221.md) | `CodexXFACTION_CN_4221` | `XFACTION_DynamicTraits` |
| [蘇清的DAMN原版轮胎维修兼容补丁 / SuQing’s DAMN Vanilla Tire Repair Compatibility Patch](docs/patches/Codex_DAMN_VanillaTires_4221.md) | `Codex_DAMN_VanillaTires_4221` | `damnlib` |
| [蘇清的Erika家具与可选调试生成器修复补丁 / SuQing’s Erika Furniture and Optional Debug Generator Fix Patch](docs/patches/Codex_DebugMenu_Generator_4221.md) | `Codex_DebugMenu_Generator_4221` | 未声明 Mod ID；另看外部构建/引擎要求 / None declared; see external build/engine requirements |
| [蘇清的批量转移库存刷新优化补丁 / SuQing’s Bulk Transfer Inventory Refresh Optimization Patch](docs/patches/Codex_InventoryTransferPerformance_4221.md) | `Codex_InventoryTransferPerformance_4221` | `CleanUI` |
| [蘇清的MFS弹药盒与弹匣显示兼容补丁 / SuQing’s MFS Ammo Box and Magazine Visual Compatibility Patch](docs/patches/Codex_MFS_AmmoVisual_Compat_4221.md) | `Codex_MFS_AmmoVisual_Compat_4221` | `ModernFirearmsSystem` |
| [蘇清的MFS附加手电快捷键修复补丁 / SuQing’s MFS Attached Flashlight Hotkey Fix Patch](docs/patches/Codex_MFS_AttachedLight_Hotkey_4221.md) | `Codex_MFS_AttachedLight_Hotkey_4221` | `ModernFirearmsSystem` |
| [蘇清的Noir枪带单人兼容补丁 / SuQing’s Noir Sling Single-player Compatibility Patch](docs/patches/Codex_NoirSling_SP_Compat_4221.md) | `Codex_NoirSling_SP_Compat_4221` | `noirrsling4-42.13patch` |
| [蘇清的拼音搜索与界面兼容补丁 / SuQing’s Pinyin Search UI Compatibility Patch](docs/patches/PinyinSearch_SafeSources_4221_LocalFix.md) | `PinyinSearch_SafeSources_4221_LocalFix` | `yxjs_PinYinSearch` |
| [蘇清的原始装备储液提示修复补丁 / SuQing’s Primitive Equipment Fluid Tooltip Fix Patch](docs/patches/Codex_PrimitiveTooltip_4221.md) | `Codex_PrimitiveTooltip_4221` | `SuPrimitiveEquipment` |
| [蘇清的批量农耕菜单筛选补丁 / SuQing’s Batch Farming Menu Filter Patch](docs/patches/SuQingBatchFarmingMenu_4221.md) | `SuQingBatchFarmingMenu_4221` | `vac_batch_farming` |
| [蘇清的They Knew沙盒文本修复补丁 / SuQing’s They Knew Sandbox Text Fix Patch](docs/patches/Codex_TheyKnew_CN_TextFix_4221.md) | `Codex_TheyKnew_CN_TextFix_4221` | `TheyKnewContinued` |
| [蘇清的True Music耳机单人兼容补丁 / SuQing’s True Music Headphones Single-player Compatibility Patch](docs/patches/Codex_TrueMusic_Headphones_4221.md) | `Codex_TrueMusic_Headphones_4221` | `truemusic` |
| [Protein Shake Training Boost / 蘇清的蛋白饮料训练强化](docs/patches/SuQingProteinTrainingBoost.md) | `SuQingProteinTrainingBoost` | `VanillaFoodsExpanded` |
| [蘇清的配方材料输入修复 / Recipe Input Guard](docs/patches/SuQingRecipeInputGuard_4221.md) | `SuQingRecipeInputGuard_4221` | `SapphCooking_B42` |
| [蘇清的饵托量产补丁 / SuQing's Chum Mass Production Patch](docs/patches/SuQingChumMassProduction.md) | `SuQingChumMassProduction` | 无 / None |

## Validation and attribution

Exact reconstruction verifies the recorded runtime bytes. It does not establish gameplay acceptance of future upstream versions, every optional combination, multiplayer or dedicated servers. The author previously reported normal play with their full B42.21 single-player setup; the 205-ID enabled snapshot from 2026-11-02 01:10 UTC+08:00 records that earlier state. Consult individual pages for actual verification limits. The automatic-container experiment and They Knew text fix are not enabled in the current main save; the former has its own repository and the latter remains in this collection.

The repository does not claim upstream code/artwork as SuQing’s original work or relicense third-party files under one blanket license. Keep original attribution, source/version constraints and provenance. Personal enabled lists, rollback copies and unrelated `.bak` files are not installable content. Runtime-required stim fallback references are restored from matching installed originals by the builder.

2026-11-08: [Protein Shake Training Boost](docs/patches/SuQingProteinTrainingBoost.md) 1.1.0 adds optional Project Iron 0.6.0 support. Strength and Fitness XP reach ×20 while both buffs are active at the default pre-workout setting. The existing Mod ID still requires Vanilla Foods Expanded.

2026-11-03 local addition: [Recipe Input Guard](docs/patches/SuQingRecipeInputGuard_4221.md) is independent of the unchanged Mustang guard. Full restart required; in-game crafting acceptance pending.


2026-11-03 publishing preparation: [Chum Mass Production Patch](docs/patches/SuQingChumMassProduction.md), no external prerequisite. In-game acceptance remains pending under the latest instruction. Included with Protein Training Boost and Recipe Input Guard in this unified source/Workshop update; consult publication receipts for actual submission results.

2026-11-06 local addition: [Boat Cabin and RV Room Compatibility Patch](docs/patches/SuQingBoatRVRoomGuard_4221.md), Mod ID `SuQingBoatRVRoomGuard_4221`. Checks shared boat/3x6 RV occupancy while retaining existing interiors. 350 behavior assertions and19 real Reader fixtures pass under each stock/current PZO runtime. The user reported the entrance working; save/reload, Viewpoint and all conflict combinations remain unverified. Local source/personal candidate only; not part of the 2026-11-03 publication snapshot and not committed, pushed or published.

2026-11-06 local addition: [Boat Crafting Nearby Materials Patch](docs/patches/SuQingBoatCraftFromFloor_4221.md). Preserves three boat recipes and skips forced input pretransfer. 54 offline assertions passed; in-game pending; not committed or published.

2026-11-06 Boat/RV room guard rc.2 fixes cross-runtime Unicode false drift rejection. 350 assertions and 19 real-reader fixtures pass in stock and active pzopt; in-game pending, not committed or published.
