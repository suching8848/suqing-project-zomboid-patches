# 蘇清的车辆军用电台兼容 / SuQing's Vehicle Military Radio Compatibility

[简体中文](#简体中文) · [English](#english)

## 简体中文

修正四款 1993 福特野马和 Pierce Arrow Quint 车载电台的旧物品 ID。 在 Build 42.22.2 单人环境加载于 `93mustangSSP` 和 `90pierceArrow` 之后。两个车包都是前置。

| Mod ID | 版本 | 本机状态 |
| --- | --- | --- |
| `SuQingVehicleRadioCompat_4222` | `0.1.1` | 已装入正式单人档，原生脚本读取通过，游戏内待验收 |

覆盖 GT、SVT Cobra R、`93mustangSSPksp2`、`93mustangSSPpd2` 和 Pierce Arrow Quint。各车型的电台部件使用 `Base.HamRadio2`。已刷出的车若电台槽为空，可用军用无线电台和螺丝刀在技工窗口补装。

0.1.1 用当前 DAMN Library 的定义补回两款 SSP 野马引用的枪架模板。五份完整车型脚本在本机重建。重建器从两个装好的工坊包 42.13 分支读取原件，核对 SHA-256，再应用单行差异。上游文件更新时重新核对。

## English

Corrects the military-radio item ID on four 1993 Ford Mustangs and the Pierce Arrow Quint. It loads after `93mustangSSP` and `90pierceArrow` on Build 42.22.2 single-player. Both vehicle packs are required.

| Mod ID | Version | Local status |
| --- | --- | --- |
| `SuQingVehicleRadioCompat_4222` | `0.1.1` | Installed in the personal save. Native script readback passed. Gameplay acceptance is pending. |

The patch covers the GT, SVT Cobra R, `93mustangSSPksp2`, `93mustangSSPpd2`, and Pierce Arrow Quint. Their radio parts use `Base.HamRadio2`. If an existing vehicle has an empty radio slot, install a Military Ham Radio from the mechanics panel with a screwdriver.

Version 0.1.1 restores the gun rack template referenced by the two SSP Mustangs using the installed DAMN Library definition.

The rebuilder checks SHA-256 of the installed 42.13 vehicle scripts before applying each one-line diff. Review the files again after an upstream update.

See the [rebuild manifest](../../rebuild-manifest.json) and the [third-party source notes](../THIRD_PARTY.md).
