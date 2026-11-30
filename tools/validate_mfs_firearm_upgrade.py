"""Offline Kahlua and Lua 5.1 checks with the installed MFS part-stat Lua."""
from __future__ import annotations

import argparse
from collections import Counter
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

from lupa.lua51 import LuaRuntime


ROOT = Path(__file__).resolve().parents[1]
MOD = ROOT / "src/SuQingMFSFirearmUpgrade_4221/42"
TESTS = ROOT / "tests/mfs_firearm_upgrade"
GAME = Path(os.environ.get("PZ_GAME_ROOT", "ProjectZomboid"))
JDK = Path(os.environ.get("JAVA_HOME", ".")) / "bin"
RUNNER = ROOT / "tests/cleanui/performance/KahluaValidation.java"
WORKSHOP = Path(os.environ.get("PZ_WORKSHOP_ROOT", GAME.parent.parent / "workshop/content/108600"))
MFS_PART_STATS = WORKSHOP / Path("3633421539/mods/Escape from Kentucky4215/42/media/lua/shared/Gun_Vars/EFK_Part_Stat_Set.lua")
MFS_LUA = MFS_PART_STATS.parents[2]
FIREARM_SCRIPTS = ROOT.parent / "suqing-l4d2-firearms/mod/SuQingL4D2Firearms/42/media/scripts"
AMMO_ITEM_KEYS = {
    "base:bullets_9mm": "Base.Bullets9mm",
    "base:bullets_45": "Base.Bullets45",
    "base:bullets_44": "Base.Bullets44",
    "base:bullets_308": "Base.308Bullets",
    "base:bullets_556": "Base.556Bullets",
    "base:shotgun_shells": "Base.ShotgunShells",
}


NEKOMATA_LUA = WORKSHOP / Path("3782173659/mods/Nekomata Ridge/common/media/lua")


def literal(value):
    level = "="
    while "]" + level + "]" in value:
        level += "="
    return "[" + level + "[" + value + "]" + level + "]"


def unique_object(pairs):
    result = dict(pairs)
    if len(result) != len(pairs):
        raise ValueError("Duplicate JSON translation key")
    return result


def check_translations(sources):
    bundles = {}
    root = MOD / "media/lua/shared/Translate"
    for language in ("EN", "CN"):
        bundles[language] = {}
        paths = sorted((root / language).glob("*.json"))
        for path in paths:
            entries = json.loads(path.read_text(encoding="utf-8-sig"), object_pairs_hook=unique_object)
            assert isinstance(entries, dict), path
            assert all(isinstance(value, str) and value.strip() for value in entries.values()), path
            assert bundles[language].keys().isdisjoint(entries), path
            bundles[language].update(entries)

    english, chinese = bundles["EN"], bundles["CN"]
    assert english and english.keys() == chinese.keys(), "CN and EN keys differ"
    placeholders = re.compile(r"%[1-9][0-9]*")
    for key, value in english.items():
        assert Counter(placeholders.findall(value)) == Counter(placeholders.findall(chinese[key])), key
    references = set(re.findall(r"\bUI_SuQingMFSFirearmUpgrade_[A-Za-z0-9_]+", "\n".join(sources)))
    references = {key for key in references if not key.endswith("_")}
    assert references <= english.keys(), f"Missing keys: {sorted(references - english.keys())}"
    return english


def build_bundle(mfs_part_stats, nekomata_lua, game, mfs_lua, firearm_scripts):
    lua_root = MOD / "media/lua"
    runtime = {}
    for side in ("shared", "client"):
        for path in sorted((lua_root / side).rglob("*.lua")):
            name = path.relative_to(lua_root / side).with_suffix("").as_posix()
            assert name not in runtime, name
            runtime[name] = path.read_text(encoding="utf-8-sig")
    assert runtime, f"No Lua under {lua_root}"
    translations = check_translations(runtime.values())
    source_map = ["local sources = {}"]
    for name, source in runtime.items():
        source_map.append(f"sources[ {literal(name)} ] = {literal(source)}")
    source_map.append(f'sources["Gun_Vars/EFK_Part_Stat_Set"] = {literal(mfs_part_stats)}')
    for module, path in {
        "TimedActions/ISReloadWeaponAction": game / "media/lua/shared/TimedActions/ISReloadWeaponAction.lua",
        "MFS/CustomGunShotSound": mfs_lua / "client/WeaponAbility/CustomGunShotSound.lua",
        "MaoMaoGlowConfig": nekomata_lua / "shared/MaoMaoGlowConfig.lua",
        "MaoMaoWeaponGlow": nekomata_lua / "client/MaoMaoWeaponGlow.lua",
        "MaoMaoDianLanZhuZuiFireVFXConfig": nekomata_lua / "shared/MaoMaoDianLanZhuZuiFireVFXConfig.lua",
        "MaoMaoDianLanZhuZuiFireVFX": nekomata_lua / "client/MaoMaoDianLanZhuZuiFireVFX.lua",
    }.items():
        source_map.append(f"sources[ {literal(module)} ] = {literal(path.read_text(encoding='utf-8-sig'))}")
    silencer_config = (mfs_lua / "shared/Gun_Vars/EFK_Silencer_Set.lua").read_text(encoding="utf-8-sig")
    silencer = re.search(r'AWCWF_SilencerSet\.Canon\["silencer_cat"\]\s*=\s*\{[^}]+\}', silencer_config)
    assert silencer, "The installed MFS standard suppressor record is missing"
    selected_silencer = "AWCWF_SilencerSet = { Canon = {} }\n" + silencer.group()
    source_map.append(f'sources["MFS/SilencerSet"] = {literal(selected_silencer)}')
    inspect_ui = (mfs_lua / "client/UI/risky_inspect_core.lua").read_text(encoding="utf-8-sig")
    panel_reader = re.search(r"(local function formatStatNumber\(.*?)(?=\nfunction riskyUI:prerender)", inspect_ui, re.S)
    assert panel_reader and 'weapon:getSoundRadius()' in panel_reader.group(1), "MFS panel noise reader changed"
    panel_source = panel_reader.group(1) + """
function MFSUpgradeReadNoisePanel(weapon)
    return getCurrentStatDisplay(weapon, "IGUI_WeaponUI_Sound")
end
"""
    source_map.append(f'sources["MFS/NoisePanelReadout"] = {literal(panel_source)}')
    source_map.append("MFSUpgradePortedGuns = {}")
    guns = {}
    for name in ("SQAzusaM4.txt", "SQSeriesFirearms.txt"):
        for ident, body in re.findall(r"^\s*item\s+(SQ\w+)\s*\{([^{}]+)\}",
                                      (firearm_scripts / name).read_text(encoding="utf-8-sig"), re.M):
            values = dict(re.findall(r"^\s*(\w+)\s*=\s*([^,\r\n]+)\s*,", body, re.M))
            if values.get("Ranged", "").upper() == "TRUE":
                assert values["IsAimedFirearm"].upper() == "TRUE"
                guns[ident] = (int(values["SoundRadius"]), int(values["SoundVolume"]), AMMO_ITEM_KEYS[values["AmmoType"]])
    assert len(guns) == 19, f"Expected the 19 existing ranged ported items: {list(guns)}"
    for ident, (radius, volume, ammo) in sorted(guns.items()):
        source_map.append(f"MFSUpgradePortedGuns['Base.{ident}'] = {{ radius = {radius}, volume = {volume}, ammo = '{ammo}' }}")
    for name, path in {
        "MaoMao": nekomata_lua.parent / "scripts/items/items_MaoMaoDianLanZhuZui.txt",
        "G17": mfs_lua.parent / "scripts/gun/9mm/cat_G17.txt",
    }.items():
        script = path.read_text(encoding="utf-8-sig")
        fields = dict(re.findall(r"(?m)^\s*Sound(Radius|Volume)\s*=\s*(\d+),", script))
        source_map.append(f"MFSUpgrade{name}Noise = {{ radius = {int(fields['Radius'])}, volume = {int(fields['Volume'])} }}")
    source_map.append("MFSUpgradeTranslations = {}")
    for key, value in translations.items():
        source_map.append(f"MFSUpgradeTranslations[ {literal(key)} ] = {literal(value)}")
    source_map.append("""
local modules = {}
for name, source in pairs(sources) do
    local chunk, reason = loadstring(source, name)
    assert(chunk, name .. ": " .. tostring(reason))
end
function require(name)
    if not sources[name] then return end
    if modules[name] == nil then
        modules[name] = assert(loadstring(sources[name], name))() or true
    end
    return modules[name]
end
""")
    cases = sorted(TESTS.glob("*.lua"))
    assert cases, f"No regression cases in {TESTS}"
    for path in cases:
        source = path.read_text(encoding="utf-8-sig")
        source_map.append(f"assert(loadstring({literal(source)}, {literal(path.name)}))()")
    source_map.append(f"return 'PASS: {len(runtime)} Lua files, {len(cases)} suites, {len(translations)} CN/EN keys'")
    return "\n".join(source_map)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--game-root", type=Path, default=GAME)
    parser.add_argument("--jdk-bin", type=Path, default=JDK)
    parser.add_argument("--mfs-part-stats", type=Path, default=MFS_PART_STATS)
    parser.add_argument("--mfs-lua", type=Path, default=MFS_LUA)
    parser.add_argument("--nekomata-lua", type=Path, default=NEKOMATA_LUA)
    parser.add_argument("--firearm-scripts", type=Path, default=FIREARM_SCRIPTS)
    parser.add_argument("--report", type=Path)
    args = parser.parse_args()

    info = dict(line.split("=", 1) for line in (MOD / "mod.info").read_text(encoding="utf-8-sig").splitlines()
                if "=" in line and not line.lstrip().startswith("#"))
    assert info["id"] == "SuQingMFSFirearmUpgrade_4221"
    assert set(info["require"].split(",")) == {"ModernFirearmsSystem", "Nekomata Ridge"}
    assert info["name"] and info["namezh"] and info["modversion"]

    bundle = build_bundle(args.mfs_part_stats.read_text(encoding="utf-8-sig"), args.nekomata_lua,
                          args.game_root, args.mfs_lua, args.firearm_scripts)
    outcome = LuaRuntime(unpack_returned_tuples=True).execute(bundle)
    print(f"Lua 5.1: {outcome}")

    game = args.game_root.resolve()
    engines = {"game Kahlua": ([game / "projectzomboid.jar"], [])}
    pzo = game / "pzopt/aot/pzopt.jar"
    if pzo.is_file():
        engines["PZO-first Kahlua"] = ([pzo, game / "projectzomboid.jar"], [])
    agent = game / "pzopt/agent/pzopt-agent.jar"
    if agent.is_file():
        engines["PZO-agent Kahlua"] = ([game / "projectzomboid.jar", game], [f"-javaagent:{agent}"])

    with tempfile.TemporaryDirectory(prefix="suqing-mfs-upgrade-") as temporary:
        work = Path(temporary)
        subprocess.run([str(args.jdk_bin / "javac.exe"), "--release", "17", "-d", str(work), str(RUNNER)],
                       cwd=work, check=True, timeout=60)
        for name in ("stdlib.lbc", "stdlib.lua"):
            shutil.copy2(game / name, work)
        suite = work / "suite.lua"
        suite.write_text(bundle, encoding="utf-8")
        for name, (jars, vm_args) in engines.items():
            classpath = os.pathsep.join(str(path) for path in [*jars, work])
            result = subprocess.run(
                [str(game / "jre64/bin/java.exe"), *vm_args, f"-Duser.home={work}", "-cp", classpath,
                 "KahluaValidation", str(suite)], cwd=work, capture_output=True, text=True,
                encoding="utf-8", errors="replace", timeout=60,
            )
            if result.returncode or f"[true, {outcome}]" not in result.stdout:
                raise RuntimeError(f"{name} failed\n{result.stdout}{result.stderr}")
            if name == "PZO-agent Kahlua" and "[pzopt-agent] active" not in result.stdout + result.stderr:
                raise RuntimeError("The installed PZO agent did not activate for the game revision.")
            print(f"{name}: {outcome}")

    if args.report:
        report = {
            "result": "PASS",
            "summary": outcome,
            "engines": ["Lua 5.1", *engines],
            "coverage": "MFS part stats and noise recalculation, real stock attack Lua, ported item eligibility, simulated items, Nekomata, GFL2 stacking and gunpowder rollback, and CN/EN UI",
            "upstream_part_stats_sha256": hashlib.sha256(args.mfs_part_stats.read_bytes()).hexdigest(),
            "candidate_sha256": {
                path.relative_to(MOD.parent).as_posix(): hashlib.sha256(path.read_bytes()).hexdigest()
                for path in sorted(MOD.rglob("*")) if path.is_file()
            },
        }
        args.report.write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()

