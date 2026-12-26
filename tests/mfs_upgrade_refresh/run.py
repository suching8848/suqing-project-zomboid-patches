"""Run the existing suite and the attachment refresh regression in Lua 5.1 and both game VMs.
Usage: python run.py [existing validator options]. Set SQ_GFL to the 0.8.7 media/lua/shared folder. SQ_MOD and SQ_REPO are optional overrides.
"""
from pathlib import Path
import os
import sys
import re

here = Path(__file__).resolve().parent
root = Path(os.environ.get("SQ_REPO", here.parents[1]))
sys.path.insert(0, str(root / "tools"))
import validate_mfs_firearm_upgrade as suite

suite.MOD = Path(os.environ.get("SQ_MOD", root / "src/SuQingMFSFirearmUpgrade_4221/42.23"))
gfl = Path(os.environ["SQ_GFL"])
baseline = suite.build_bundle

def extended(stats, neko, game, mfs, scripts):
    bundle = baseline(stats, neko, game, mfs, scripts)
    body, summary = bundle.rsplit("\nreturn 'PASS:", 1)
    files = {
        "GFL2WeaponBalance": gfl / "GFL2WeaponBalance.lua",
        "GFL2WeaponAttachments": gfl / "GFL2WeaponAttachments.lua",
        "MFS": mfs / "client/WeaponAbility/CustomGunShotSound.lua",
        "Stats": mfs / "shared/Gun_Vars/EFK_Part_Stat_Set.lua",
    }
    for key, path in files.items():
        body += f'\nsources["{key}"] = {suite.literal(path.read_text(encoding="utf-8-sig"))}'
    ui = (mfs / "client/UI/risky_inspect_core.lua").read_text(encoding="utf-8-sig")
    fmt = re.search(r"(local function formatStatNumber\(.*?)(?=\nfunction riskyUI:prerender)", ui, re.S)
    body += "\n" + fmt.group(1) + "\n" + (here / "refresh.lua").read_text(encoding="utf-8")
    body += "\n" + (here / "java088.lua").read_text(encoding="utf-8")
    # Each case supplies its own module cache and event table.
    fields = {
        "Gun_Vars/EFK_Part_Stat_Set": mfs / "shared/Gun_Vars/EFK_Part_Stat_Set.lua",
        "SuQingMFSFirearmUpgrade/Core": suite.MOD / "media/lua/shared/SuQingMFSFirearmUpgrade/Core.lua",
        "ZZ_GFL2ModernFirearmsCompat": gfl.parent / "client/ZZ_GFL2ModernFirearmsCompat.lua",
        **{id: gfl / (id+".lua") for id in ("ZZ_GFL2ModernFirearmsSharedCompat", "GFL2SignatureMagazines",
            "GFL2SignatureWeapon", "GFL2WeaponBalance", "GFL2WeaponAttachments")},
    }
    body += "\nlocal input={}"
    for id,p in fields.items():
        body += f'\ninput["{id}"] = {suite.literal(p.read_text(encoding="utf-8-sig"))}'
    test = "local sources,sequence=...\n" + (here / "guard.lua").read_text(encoding="utf8")
    body += "\nlocal scenario=assert(loadstring(" + suite.literal(test) + ",'guard'))"
    for mode in ("guardFirst","clientFirst","changed","client","server"):
        body += f'\nassert(scenario(input,"{mode}"))'
    return body + "\nreturn 'PASS:" + summary.replace("5 suites", "7 suites incl. legacy + Java GFL2 refresh + 5 guard scenarios")

suite.build_bundle = extended
if __name__ == "__main__":
    suite.main()
