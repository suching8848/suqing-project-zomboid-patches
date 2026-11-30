"""Build the two Tailor's Bench adapters from the verified installed scripts."""

import argparse
import hashlib
import json
import re
from collections import defaultdict
from decimal import Decimal, ROUND_HALF_UP
from pathlib import Path

VERSION = "0.2.0"
GAME_VERSION = "42.22.2"
TEMPLATES = {
    "Summer": ("SummerLining", "缝上夏衬", "Sew Summer Lining"),
    "Winter": ("WinterLining", "缝上冬衬", "Sew Winter Lining"),
    "WinterSmall": ("WinterLiningSmall", "给配饰缝上冬衬", "Sew Winter Lining on Accessories"),
    "Waterproof": ("Waterproof", "给衣物加防水层", "Waterproof Clothing"),
    "RemoveSummer": ("RemoveSummerLining", "拆除夏衬", "Remove Summer Lining"),
    "RemoveWinter": ("RemoveWinterLining", "拆除冬衬", "Remove Winter Lining"),
    "RemoveWaterproof": ("RemoveWaterproof", "拆除防水层", "Remove Waterproofing"),
    "RefurbishCotton": ("RefurbishCotton", "翻新棉质衣物", "Refurbish Cotton Clothing"),
    "RefurbishDenim": ("RefurbishDenim", "翻新牛仔衣物", "Refurbish Denim Clothing"),
    "RefurbishLeather": ("RefurbishLeather", "翻新皮革衣物", "Refurbish Leather Clothing"),
    "ResoleShoes": ("ResoleShoes", "更换鞋底", "Resole Shoes"),
}
SUFFIX = {
    "Summer": ("Summer", "夏衬", "Summer Lining"),
    "Winter": ("Winter", "冬衬", "Winter Lining"),
    "WinterSmall": ("Winter", "冬衬", "Winter Lining"),
    "Waterproof": ("Waterproof", "防水", "Waterproof"),
}
BODY = re.compile(r"^\s*item\s+(\w+)\s*\{([^{}]*)\}", re.MULTILINE)
FIELD = re.compile(r"[ \t\r\n]*(\w+)[ \t]*=[ \t]*([^,]+),")
MAPPED_INPUT = re.compile(r"(?m)^(\s*item 1 )\[[^\r\n]+?\]( mappers\[(\w+)\][^\r\n]*)$")
LIMITED_FIELDS = {
    "ReplaceTypes", "DoubleClickRecipe",
    "OnCreate", "AttachmentType", "AttachmentReplacement", "AlarmSound", "AttachmentsProvided",
    "CanStoreWater", "Capacity", "CanBeActivated", "CanBandage",
}
LIMITED_TAGS = ("caplight", "molle", "container", "hotbar", "powerarmor")
ASSET_FIELDS = ("ClothingItem", "Icon", "BodyLocation")
CARE = {"RefurbishCotton", "RefurbishDenim", "RefurbishLeather", "ResoleShoes"}
SMALL_SLOTS = {"base:socks", "base:hands", "base:hat"}
COAT_SLOTS = {"base:jacket", "base:jacketsuit", "base:jackethat", "base:jackethat_bulky", "base:fullsuit"}


def read_script(path):
    return path.read_text(encoding="utf-8-sig")


def without_comments(text):
    return re.sub(r"/\*.*?\*/|//[^\n]*", "", text, flags=re.DOTALL)


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def write_json(path, value):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def load_item(path, name):
    script = without_comments(read_script(path))
    if re.findall(r"\bmodule\s+(\w+)", script) != ["Base"]:
        raise ValueError(f"{path} does not declare exactly one Base module")
    matches = [body for item, body in BODY.findall(script) if item == name]
    if len(matches) != 1:
        raise ValueError(f"{path} has {len(matches)} definitions for Base.{name}")
    entries = [(key, value.strip()) for key, value in FIELD.findall(matches[0])]
    remainder = FIELD.sub("", matches[0]).replace(",", "").strip()
    if remainder:
        raise ValueError(f"{path}: cannot safely read all fields of Base.{name}: {remainder!r}")
    props = {}
    for key, value in entries:
        prior = props.setdefault(key, value)
        if prior != value:
            raise ValueError(f"{path}: conflicting {key} definitions for Base.{name}")
    forbidden = props.keys() & LIMITED_FIELDS
    if (props.get("ItemType") != "base:clothing" or forbidden
            or any(field not in props for field in ASSET_FIELDS)
            or any(tag in props.get("Tags", "").lower() for tag in LIMITED_TAGS)):
        raise ValueError(f"Base.{name} needs manual review; restricted fields: {sorted(forbidden)}")
    return props


def number(props, key, default="0"):
    return Decimal(props.get(key, default))


def fmt(value):
    return format(Decimal(value).quantize(Decimal("0.01"), rounding=ROUND_HALF_UP).normalize(), "f")


def altered(original, effect, name):
    props = {k: v for k, v in original.items() if k != "DisplayName"}
    ins = number(original, "Insulation")
    wind = number(original, "WindResistance")
    water = number(original, "WaterResistance")
    # The B42.22.2 Item constructor defaults omitted Weight to 1.
    weight = number(original, "Weight", "1")
    if effect == "Summer":
        if ins <= 0:
            raise ValueError(f"{name}: summer lining requires positive base insulation")
        props["Insulation"] = fmt(ins * Decimal("0.65"))
        props["WindResistance"] = fmt(max(0, wind - Decimal("0.20")))
    elif effect == "WinterSmall":
        props["Insulation"] = fmt(max(ins, min(1, ins + Decimal("0.20"))))
        props["Weight"] = fmt(weight + Decimal("0.10"))
    elif effect == "Winter":
        props["Insulation"] = fmt(max(ins, min(1, ins + Decimal("0.30"))))
        props["WindResistance"] = fmt(max(wind, min(1, wind + Decimal("0.20"))))
        coat = original["BodyLocation"].lower() in COAT_SLOTS
        props["Weight"] = fmt(weight + Decimal("0.50" if coat else "0.30"))
    elif effect == "Waterproof":
        if water >= Decimal("0.80"):
            raise ValueError(f"{name}: base waterproofing already meets the target")
        props["WaterResistance"] = "0.8"
        props["Weight"] = fmt(weight + Decimal("0.20"))
    return props


def recipe_prefix(path, name):
    script = read_script(path)
    qualified = re.escape("TM_" + name)
    start = re.search(rf"(?m)^    craftRecipe {qualified}\s*\{{\s*\n", script)
    if not start:
        raise ValueError(f"{path} is missing the TM_{name} recipe")
    mapper = re.search(r"(?m)^        itemMapper (\w+)\s*\n", script[start.end():])
    if not mapper:
        raise ValueError(f"{name}: upstream changed its recipe mapper")
    header = script[start.end():start.end() + mapper.start()]
    inputs = list(MAPPED_INPUT.finditer(header))
    mapper_name = mapper[1]
    if (len(inputs) != 1 or inputs[0][3] != mapper_name
            or header.count(f"item 1 mapper:{mapper_name},") != 1
            or re.search(r"(?m)^    craftRecipe|\b(?:OnTest|OnCreate|OnCanPerform)\b", header)
            or "flags[IsNotWorn;" not in inputs[0][2]):
        raise ValueError(f"{name}: upstream changed its clothing input/mapping/handler")
    return header, mapper_name


def build_recipe(path, effect, name, pairs):
    template = TEMPLATES[effect][0]
    header, mapper = recipe_prefix(path, template)
    sources = ";".join(source for source, _ in pairs)
    header = MAPPED_INPUT.sub(lambda match: f"{match[1]}[{sources}]{match[2]}", header, count=1)
    mapping = "".join(f"            {output} = {source},\n" for source, output in pairs)
    return (f"    craftRecipe {name}\n    {{\n{header}        itemMapper {mapper}\n"
            f"        {{\n{mapping}        }}\n    }}\n"), mapper


def mod_descriptions(spec):
    return {
        "EN": f"Tailor selected {spec['label']['EN']} garments at Tailor's Bench. Build {GAME_VERSION} single-player.",
        "CN": f"在裁缝工作台改造部分{spec['label']['CN']}衣物。适用于 B{GAME_VERSION} 单人。",
    }


def write_mod_info(path, spec, descriptions):
    text = (
        f"name={spec['title']['EN']}\nnamezh={spec['title']['CN']}\n"
        f"id={spec['id']}\nauthor=蘇清\nmodversion={VERSION}\n"
        f"versionMin={GAME_VERSION}\nversionMax={GAME_VERSION}\n"
        f"require=TerziMasasi,{spec['source_id']}\nloadModAfter=TerziMasasi,{spec['source_id']}\n"
        f"description={descriptions['EN']}\ndescriptionzh={descriptions['CN']}\n"
    )
    path.write_text(text, encoding="utf-8")


def add_pair(pairs, mode, source, output):
    if source in pairs[mode]:
        raise ValueError(f"{mode}: duplicate {source}")
    pairs[mode][source] = output


def validate_modes(name, props, modes):
    slot = props["BodyLocation"].lower()
    fabric = props.get("FabricType")
    if not modes or len(modes) != len(set(modes)) or set(modes) - (set(SUFFIX) | CARE):
        raise ValueError(f"{name}: unknown or repeated operations")
    if (set(modes) & (CARE - {"ResoleShoes"})) - {f"Refurbish{fabric}"}:
        raise ValueError(f"{name}: tailoring material does not match {fabric}")
    if "WinterSmall" in modes and (slot not in SMALL_SLOTS or "Winter" in modes):
        raise ValueError(f"{name}: check accessory lining category")
    if ("ResoleShoes" in modes) != (slot == "base:shoes"):
        raise ValueError(f"{name}: check shoe recipe category")
    if "Waterproof" in modes and slot not in COAT_SLOTS:
        raise ValueError(f"{name}: waterproofing is approved only for outer layers")


def clothing_extra(name, props):
    raw = props.get("ClothingItemExtra", "")
    options = props.get("ClothingItemExtraOption", "")
    if not raw and not options:
        return []
    peers = [part.strip().removeprefix("Base.") for part in raw.split(";")]
    labels = [part.strip() for part in options.split(";")]
    if len(peers) != len(labels) or not all(labels) or len(peers) != len(set(peers)):
        raise ValueError(f"Base.{name}: invalid ClothingItemExtra target/option pairing")
    if any(not re.fullmatch(r"\w+", peer) or peer == name for peer in peers):
        raise ValueError(f"Base.{name}: invalid or unsupported ClothingItemExtra target {raw}")
    return peers


def check_families(items):
    for name, data in items.items():
        for peer in data["peers"]:
            other = items.get(peer)
            if other is None or name not in other["peers"]:
                raise ValueError(f"Base.{name}: ClothingItemExtra family must include reciprocal peer Base.{peer}")
            if set(data["modes"]) != set(other["modes"]):
                raise ValueError(f"Base.{name}: ClothingItemExtra peer Base.{peer} must have the same operations")


def build_mod(workshop, tailor_path, destination, spec):
    branch = workshop / spec["source_folder"]
    mod_info = branch / "mod.info"
    ids = re.findall(r"(?m)^id=([^\r\n]+)", read_script(mod_info))
    if ids != [spec["source_id"]]:
        raise ValueError(f"{mod_info} has unexpected Mod ID {ids!r}")
    media = destination / spec["id"] / "42/media"
    scripts = media / "scripts"
    translations = {lang: {"ItemName": {}, "Recipes": {}} for lang in ("CN", "EN")}
    items = []
    item_scripts = []
    pairs = defaultdict(dict)
    source_files = {str(mod_info): sha(mod_info)}
    scripts_branch = branch.parent / spec["scripts_branch"] if "scripts_branch" in spec else branch
    selections = {}
    for filename, item, cn, en, modes in spec["items"]:
        if item in selections:
            raise ValueError(f"Duplicate source in {spec['id']}: Base.{item}")
        source = scripts_branch / "media/scripts" / filename
        source_files[str(source)] = sha(source)
        props = load_item(source, item)
        validate_modes(item, props, modes)
        selections[item] = {"path": source, "cn": cn, "en": en, "modes": modes, "props": props,
                            "peers": clothing_extra(item, props)}
    check_families(selections)
    for item, selection in selections.items():
        cn, en = selection["cn"], selection["en"]
        modes = selection["modes"]
        props = selection["props"]
        base = f"Base.{item}"
        record = {"source": base, "name_cn": cn, "name_en": en, "file": str(selection["path"]),
                  "slot": props["BodyLocation"], "variants": {}, "operations": modes,
                  "clothing_extra": [f"Base.{peer}" for peer in selection["peers"]]}
        repairs = [mode for mode in modes if mode not in SUFFIX]
        for mode in repairs:
            add_pair(pairs, mode, base, base)
        for mode in (operation for operation in modes if operation in SUFFIX):
            suffix, suffix_cn, suffix_en = SUFFIX[mode]
            variant = f"{spec['prefix']}_{item}_{suffix}"
            qualified = f"Base.{variant}"
            if qualified in translations["CN"]["ItemName"]:
                raise ValueError(f"Duplicate variant: {qualified}")
            changed = altered(props, mode, qualified)
            extra = [f"Base.{spec['prefix']}_{peer}_{suffix}" for peer in selection["peers"]]
            if extra:
                changed["ClothingItemExtra"] = ";".join(extra)
            lines = [f"    item {variant}", "    {"]
            lines.extend(f"        {key} = {value}," for key, value in changed.items())
            item_scripts.append("\n".join(lines + ["    }", ""]))
            add_pair(pairs, mode, base, qualified)
            add_pair(pairs, f"Remove{suffix}", qualified, base)
            for repair in repairs:
                add_pair(pairs, repair, qualified, qualified)
            names = {"CN": f"{cn}（{suffix_cn}）", "EN": f"{en} ({suffix_en})"}
            for lang in names:
                translations[lang]["ItemName"][qualified] = names[lang]
            record["variants"][mode] = {"id": qualified, "name_cn": names["CN"],
                                         "name_en": names["EN"], "clothing_extra": extra}
        items.append(record)

    recipes, recipe_scripts = [], []
    for effect, (_, cn, en) in TEMPLATES.items():
        if effect not in pairs:
            continue
        name = f"{spec['prefix']}_{effect}"
        text, mapper = build_recipe(tailor_path, effect, name, list(pairs[effect].items()))
        recipe_scripts.append(text)
        translations["CN"]["Recipes"][name] = f"{cn}（{spec['label']['CN']}）"
        translations["EN"]["Recipes"][name] = f"{en} ({spec['label']['EN']})"
        recipes.append({"id": name, "operation": effect, "mapper": mapper, "mappings": pairs[effect]})
    scripts.mkdir(parents=True, exist_ok=True)
    descriptions = mod_descriptions(spec)
    write_mod_info(media.parent / "mod.info", spec, descriptions)
    (scripts / f"{spec['prefix']}_Items.txt").write_text(
        "module Base\n{\n" + "\n".join(item_scripts) + "}\n", encoding="utf-8",
    )
    (scripts / f"{spec['prefix']}_Recipes.txt").write_text(
        "module Base\n{\n" + "\n".join(recipe_scripts) + "}\n", encoding="utf-8",
    )
    for language, groups in translations.items():
        groups["Mod"] = {"name": spec["title"][language], "description": descriptions[language]}
        for group, content in groups.items():
            write_json(media / "lua/shared/Translate" / language / f"{group}.json", content)
    return {"id": spec["id"], "source_id": spec["source_id"], "items": items,
            "recipes": recipes, "item_count": len(items), "variant_count": len(item_scripts),
            "source_files": source_files}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--workshop", type=Path, required=True, help="Steam Workshop content/108600")
    parser.add_argument("--tailor", type=Path, required=True, help="B42 branch of Tailor's Bench")
    parser.add_argument("--output", type=Path, required=True, help="Output root for the two mod folders")
    parser.add_argument("--report", type=Path, required=True, help="Write source hashes and exact recipe inventory")
    args = parser.parse_args()
    config = json.loads(Path(__file__).with_name("tailor_clothing_targets.json").read_text(encoding="utf-8"))
    tailor = args.tailor / "media/scripts/TerziMasasi_recipes_v2.txt"
    report = {
        "game": GAME_VERSION, "version": VERSION, "tailor_recipe_source": str(tailor),
        "tailor_recipe_sha256": sha(tailor),
        "mods": [build_mod(args.workshop, tailor, args.output, spec) for spec in config["mods"]],
    }
    write_json(args.report, report)
    for mod in report["mods"]:
        print(f"{mod['id']}: {mod['item_count']} items, {mod['variant_count']} variants, {len(mod['recipes'])} recipes")


if __name__ == "__main__":
    main()
