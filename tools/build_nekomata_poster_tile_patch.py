"""Rebuild the two sparse tile property overlays for Nekomata Ridge, Build 42.22.2."""
import argparse
import io
import struct
from pathlib import Path

SHEET = "nekoneko_haibao_nijigen"
PORTRAITS = SHEET + "02"
TARGET = Path(__file__).resolve().parents[1] / "src/SuQingNekomataPosterFix_4222/42/media/suqing_nekomata_posters.patch.tiles"


def fixes():
    posters = {}
    for i in range(4):
        posters[i] = {"SpriteGridPos": f"{i},0"}
    for i in range(8, 13):
        posters[i] = {"Facing": "E"}
    for i in range(27, 30):
        posters[i] = {"SpriteGridPos": f"0,{i-27}", "Facing": "E"}
    # Three formerly incompatible panels remain independently collectible.
    for i in range(32, 35):
        posters[i] = {"MoveType": "WallObject", "CustomName": f"Panel {i-31}", "SpriteGridPos": "0,0"}
    for i in (35, 36, 37, 40, 41):
        posters[i] = {"MoveType": "WallObject", "Facing": "E"}
    for i in range(48, 52):
        posters[i] = {"MoveType": "WallObject", "SpriteGridPos": "0,0"}
    portraits = {i: {"SpriteGridPos": "0,0", "Facing": "E", "MoveType": "WallObject",
                     "WallOverlay": "", "attachedW": ""} for i in range(4)}
    # Keep 236 and 237 as independent names for items already in the player's inventory.
    portraits[0]["CustomName"] = "Portrait A Left"
    portraits[3]["CustomName"] = "Portrait B Right"
    return {SHEET: posters, PORTRAITS: portraits}


def build(original):
    src = io.BytesIO(original)
    dest = io.BytesIO()
    read_int = lambda: struct.unpack("<i", src.read(4))[0]
    wanted = fixes()
    if src.read(4) != b"tdef" or read_int() != 1:
        raise ValueError("Expected a version 1 tdef file")
    dest.write(b"tdef" + struct.pack("<ii", 1, len(wanted)))
    found = set()
    for _ in range(read_int()):
        name_line, image_line = src.readline(), src.readline()
        sheet = name_line.strip().decode()
        dimensions = src.read(16)
        _, _, _, count = struct.unpack("<4i", dimensions)
        if sheet in wanted:
            if sheet in found or max(wanted[sheet]) >= count:
                raise ValueError(f"Unexpected sheet layout for {sheet}")
            found.add(sheet)
            # Keep zero-property slots so the game's second grid pass sees every original group.
            dest.write(name_line + image_line + dimensions)
        for index in range(count):
            props = {src.readline().strip().decode(): src.readline().strip().decode() for _ in range(read_int())}
            if sheet not in wanted:
                continue
            changes = wanted[sheet].get(index, {})
            if changes and not {"IsMoveAble", "Facing", "GroupName", "CustomName", "SpriteGridPos"} <= props.keys():
                raise ValueError(f"Unexpected upstream definition for {sheet}_{index}")
            delta = {k: v for k, v in changes.items() if props.get(k) != v}
            dest.write(struct.pack("<i", len(delta)))
            for key, value in delta.items():
                dest.write(f"{key}\n{value}\n".encode())
    if found != wanted.keys() or src.read(1):
        raise ValueError("Unexpected tile definition contents")
    return dest.getvalue()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("upstream", type=Path, help="Active Nekomata Ridge media/nekoneko.tiles")
    parser.add_argument("--output", type=Path, default=TARGET)
    args = parser.parse_args()
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_bytes(build(args.upstream.read_bytes()))
