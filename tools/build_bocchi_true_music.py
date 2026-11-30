"""Generate the local True Music carriers from Sneawy's installed music pack.

The builder reads the eight release tables as data and never executes upstream Lua.
Audio and thumbnails stay in the resulting local mod directory.
"""

import argparse
import hashlib
import json
import re
import shutil
from dataclasses import dataclass
from pathlib import Path, PurePosixPath
from tempfile import TemporaryDirectory

import soundfile


SOURCE_MOD_ID = "NM_KessokuBand"
RELEASES = {
    "KessokuBand": ("KessokuBand", "结束乐队", 14),
    "KessokuBandWewill": ("WeWill", "结束乐队 · We will", 4),
    "ReKessokuBand": ("ReKessokuBand", "Re：结束乐队", 6),
    "KessokuBandIntotheLight": ("IntoTheLight", "结束乐队 · 向着光", 4),
    "KessokuBandseisyuncomplex": ("SeisyunComplex", "结束乐队 · 青春情结", 4),
    "KessokuBandDoppelgangerReRe": ("DoppelgangerReRe", "结束乐队 · Doppelganger 与 Re：Re：", 2),
    "KessokuBandShineasusualNowImgoingfromunderground": (
        "ShineFromUnderground", "结束乐队 · 平凡地闪耀与现在，我将从地下出发", 2,
    ),
    "KessokuBandKIRARATributeCollection": ("KiraraTribute", "结束乐队 · KIRARA 致敬合辑", 7),
}

TRACK_NAMES_CN = {
    "hitoribocchi tokyo": "独自一人的东京",
    "I can't sing a love song": "情歌唱不出口",
    "If I could be a constellation": "若能化作星座",
    "Karakara": "咔啦咔啦",
    "Guitar, Loneliness and Blue Planet": "吉他、孤独与蓝色星球",
    "Rockn' Roll, Morning Light Falls on You": "若能被晨光映照",
    "Secret base": "秘密基地",
    "seisyun complex": "青春情结",
    "That band": "那个乐队",
    "The Little Sea": "小小的海",
    "What is wrong with": "有什么不好",
    "Never forget": "永不忘怀",
    "Bundle up your dreams": "将梦想束在一起",
    "milky way": "银河",
    "Planet": "行星",
    "Shine as usual": "平凡地闪耀",
    "Chronostasis": "时间静止",
    "Me and the three primary colors": "我与三原色",
    "Now, I'm going from underground": "现在，我将从地下出发",
    "Into the Light": "向着光",
    "Blue Spring and Western Sky": "青春与西天",
    "Drama Part One Day Kessoku Band Pt.1": "广播剧 · 结束乐队的一天 1",
    "Drama Part One Day Kessoku Band Pt.2": "广播剧 · 结束乐队的一天 2",
}
SOURCE_MOVIE_TRACK = '結束バンド「月並みに輝け」／ 「劇場総集編ぼっち・ざ・ろっく！ Re：」オープニングテーマ'
KINDS = (
    ("Cassette", "磁带", "TCTape2"),
    ("Vinyl", "黑胶", "TCVinylrecord2"),
)


@dataclass(frozen=True)
class Track:
    id: str
    title_en: str
    title_cn: str
    source_audio: Path
    origin: str
    single_id: str | None = None


@dataclass(frozen=True)
class Release:
    id: str
    title_en: str
    title_cn: str
    source_id: str
    tracks: tuple[Track, ...]


def read(path):
    return path.read_text(encoding="utf-8-sig")


def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text.rstrip() + "\n", encoding="utf-8", newline="\n")


def write_json(path, data):
    write(path, json.dumps(data, ensure_ascii=False, indent=4))


def exactly_one(matches, label):
    values = list(matches)
    if len(values) != 1:
        raise ValueError(f"Expected one {label}; found {len(values)}")
    return values[0]


def local_asset(source, relative):
    relative = PurePosixPath(relative)
    if relative.is_absolute() or ".." in relative.parts or ":" in str(relative) or "\\" in str(relative):
        raise ValueError(f"Unexpected source asset path: {relative}")
    roots = (source / "42", source / "common")
    return exactly_one((root / relative for root in roots if (root / relative).is_file()), relative)


def localized_track_name(label):
    if label == SOURCE_MOVIE_TRACK:
        return "Shine as usual (film opening)", "平凡地闪耀（剧场版片头曲）"
    base = label.removesuffix("-instrumental-")
    chinese = TRACK_NAMES_CN.get(base, base)
    if base != label:
        return base + " (instrumental)", chinese + "（伴奏版）"
    return label, chinese


def load_upstream(source):
    if not re.search(rf"^id={SOURCE_MOD_ID}\s*$", read(source / "42/mod.info"), re.MULTILINE):
        raise ValueError("The source directory must contain the installed NM_KessokuBand package")

    scripts = source / "42/media/scripts"
    lua = source / "42/media/lua/shared"
    source_audio = dict(re.findall(
        r"\bsound\s+(\w+)\s*\{[^}]*?\bfile\s*=\s*([^,}]+)\s*,",
        read(scripts / "NMB_NM_KessokuBand_Sounds.txt"), re.DOTALL,
    ))
    upstream_icons = dict(re.findall(
        r"\bitem\s+(\w+)\s*\{[^}]*?\bIcon\s*=\s*(\w+)\s*,",
        read(scripts / "NMB_NM_KessokuBand_Items.txt"), re.DOTALL,
    ))
    translations = json.loads(read(source / "common/media/lua/shared/Translate/EN/UI.json"))
    releases = []
    for source_id, (release_id, title_cn, expected_count) in RELEASES.items():
        raw = read(lua / f"NM_KessokuBand_Album_{source_id}.lua")
        title_en = exactly_one(re.findall(r'^\s*title\s*=\s*"([^"]+)"', raw, re.MULTILINE), f"title for {source_id}")
        entries = exactly_one(re.findall(r"^            full = \{\s*(.*?)^            \},", raw, re.MULTILINE | re.DOTALL), f"full list for {source_id}")
        rows = re.findall(r'\{ label = "(\w+)", sound = "(\w+)", trackNumber = (\d+) \}', entries)
        if [int(row[2]) for row in rows] != list(range(1, expected_count + 1)):
            raise ValueError(f"Unexpected full track sequence for {source_id}")
        tracks = []
        for label_key, sound_id, track_number in rows:
            title = localized_track_name(translations[label_key])
            audio = local_asset(source, source_audio[sound_id].strip())
            tracks.append(Track(f"{release_id}{int(track_number):02}", *title, audio, title_en))
        releases.append(Release(release_id, title_en, title_cn, source_id, tuple(tracks)))

    single_source = read(lua / "NM_KessokuBand_Album_SinglesGroup9.lua")
    singles = []
    for source_id in re.findall(r'^GlobalMusic\["(\w+)Cassette"\] = "nm_carrier_cassette"', single_source, re.MULTILINE):
        title = localized_track_name(translations[f"UI_NM_KessokuBand_{source_id}_Song_01"])
        aliases = {source_audio[source_id + kind].strip() for kind in ("Cassette", "Vinyl", "CD")}
        audio = local_asset(source, exactly_one(aliases, f"audio for single {source_id}"))
        singles.append(Track(f"Single{source_id[:1].upper()}{source_id[1:]}", *title, audio, "", source_id))
    if len(singles) != 8 or len({track.source_audio for release in releases for track in release.tracks} |
                                 {track.source_audio for track in singles}) != 51:
        raise ValueError("Source track coverage no longer matches this edition of the Workshop pack")
    return releases, singles, upstream_icons


def pcm_hash(path):
    with soundfile.SoundFile(path) as audio:
        if audio.frames <= 0 or audio.format != "OGG":
            raise ValueError(f"Empty or invalid Ogg audio: {path}")
        checksum = hashlib.sha256(f"{audio.samplerate}:{audio.channels}:{audio.frames}:".encode("ascii"))
        for block in audio.blocks(blocksize=65536, dtype="float32", always_2d=True):
            checksum.update(block.astype("<f4", copy=False).tobytes())
        return checksum.hexdigest()


def media_name(kind, identifier):
    return kind + "SQBocchi" + identifier


def lua_string(value):
    encoded = ['"']
    for character in value.encode("utf-8"):
        if 32 <= character <= 126 and character not in (34, 92):
            encoded.append(chr(character))
        else:
            encoded.append(f"\\{character:03}")
    encoded.append('"')
    return "".join(encoded)


def lua_row(fields, extra=None):
    parts = [f"{key} = {lua_string(value)}" for key, value in fields.items()]
    if extra:
        parts.append(extra)
    return "        { " + ", ".join(parts) + " },"


def block(kind, name, properties):
    return "\n".join([f"    {kind} {name}", "    {", *properties, "    }"])


def module_file(module, blocks):
    return f"module {module}\n{{\n" + "\n\n".join(blocks) + "\n}"


def sound_block(name, file_path, private):
    return block("sound", name, [
        "        category = True Music,",
        "        master = Ambient,",
        f"        is3D = {'false' if private else 'true'},",
        "        loop = false,",
        "        clip",
        "        {",
        f"            file = {file_path},",
        "            volume = 1.0," if private else "            distanceMax = 100,",
        "        }",
    ])


def copy_thumbnail(source, output, icon, media_id):
    path = source / f"common/media/textures/Item_{icon}.png"
    if not path.is_file():
        return None
    data = path.read_bytes()
    if len(data) < 24 or data[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError(f"Invalid source thumbnail: {path}")
    destination = output / f"common/media/textures/Item_{media_id}.png"
    destination.parent.mkdir(parents=True, exist_ok=True)
    destination.write_bytes(data)
    return media_id


def write_package(source, output, releases, singles, upstream_icons):
    tracks = [track for release in releases for track in release.tracks] + singles
    album_blocks, source_blocks, sounds = [], [], []
    ui = {lang: {} for lang in ("CN", "EN")}
    items = {lang: {} for lang in ("CN", "EN")}
    audio_by_pcm = {}
    track_rows, album_rows = [], []

    def add_item(module, item, name_cn, name_en, icon, world_model, album=False):
        items["CN"][module + "." + item] = name_cn
        items["EN"][module + "." + item] = name_en
        properties = [
            "        ItemType = base:normal,",
            "        DisplayCategory = Entertainment,",
            "        Weight = 0.02,",
            f"        Icon = {icon},",
            f"        WorldStaticModel = Tsarcraft.{world_model},",
        ]
        if album:
            properties.append("        OnCreate = SQMusic.onCreateAlbum,")
        (album_blocks if album else source_blocks).append(block("item", item, properties))

    for track in tracks:
        digest = pcm_hash(track.source_audio)
        if digest not in audio_by_pcm:
            audio_file = f"media/sound/SQBocchi/{track.id}.ogg"
            destination = output / "common" / audio_file
            destination.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(track.source_audio, destination)
            audio_by_pcm[digest] = audio_file
        audio_file = audio_by_pcm[digest]
        private = f"SQBocchiPrivate{track.id}"
        sounds.append(sound_block(private, audio_file, private=True))
        label_key = f"UI_SQBocchi_Track_{track.id}"
        ui["CN"][label_key], ui["EN"][label_key] = track.title_cn, track.title_en
        for kind, chinese_kind, stock in KINDS:
            item = media_name(kind, track.id)
            icon = None
            if track.single_id:
                origin_icon = upstream_icons[track.single_id + kind]
                icon = copy_thumbnail(source, output, origin_icon, item)
            origin_en = f" [{track.origin}]" if track.origin else ""
            origin_cn = f"〔{track.origin}〕" if track.origin else ""
            add_item("Tsarcraft", item, f"{track.title_cn}{origin_cn}（{chinese_kind}）",
                     f"{track.title_en}{origin_en} ({kind})", icon or stock, stock)
            sounds.append(sound_block(item, audio_file, private=False))
        track_rows.append(lua_row({
            "id": "SQBocchi" + track.id,
            "labelKey": label_key,
            "title": track.title_en,
            "titleCN": track.title_cn,
            "titleEN": track.title_en,
            "publicSound": media_name("Cassette", track.id),
            "privateSound": private,
            "cassette": "Tsarcraft." + media_name("Cassette", track.id),
            "vinyl": "Tsarcraft." + media_name("Vinyl", track.id),
        }, ", ".join(field for applies, field in ((track.single_id, "single = true"),
                                                   (track.title_en.startswith("Drama Part "), "talk = true")) if applies)))

    for release in releases:
        label_key = f"UI_SQBocchi_Album_{release.id}"
        ui["CN"][label_key], ui["EN"][label_key] = release.title_cn, release.title_en
        for kind, chinese_kind, stock in KINDS:
            item = media_name(kind, "Album" + release.id)
            source_icon = upstream_icons.get(release.source_id + kind + "A") or upstream_icons[release.source_id + kind]
            icon = copy_thumbnail(source, output, source_icon, item)
            add_item("SQMusic", item, f"{release.title_cn}（{chinese_kind}专辑）",
                     f"{release.title_en} ({kind} album)", icon or stock, stock, album=True)
        sequence = ", ".join(lua_string("SQBocchi" + track.id) for track in release.tracks)
        album_rows.append(lua_row({
            "id": "SQBocchiAlbum" + release.id,
            "labelKey": label_key,
            "title": release.title_en,
            "titleCN": release.title_cn,
            "titleEN": release.title_en,
            "cassette": "SQMusic." + media_name("Cassette", "Album" + release.id),
            "vinyl": "SQMusic." + media_name("Vinyl", "Album" + release.id),
        }, "tracks = { " + sequence + " }"))

    media = output / "42/media"
    data = ["-- Generated from the local Workshop pack by build_local.py.",
            "SQMusicBocchiData = {", "    tracks = {", *track_rows, "    },",
            "    albums = {", *album_rows, "    },", "}", "return SQMusicBocchiData"]
    write(media / "lua/shared/SQMusicBocchi/Data.lua", "\n".join(data))
    write(media / "scripts/SQBocchi_Albums.txt", module_file("SQMusic", album_blocks))
    write(media / "scripts/SQBocchi_Sources.txt", module_file("Tsarcraft", source_blocks))
    write(media / "scripts/SQBocchi_Sounds.txt", module_file("Tsarcraft", sounds))
    for lang in ui:
        translate = output / f"common/media/lua/shared/Translate/{lang}"
        write_json(translate / "UI.json", ui[lang])
        write_json(translate / "ItemName.json", items[lang])
    for name in ("poster.png", "icon.png"):
        shutil.copyfile(source / "42" / name, output / "42" / name)
    print(f"{len(releases)} releases, {len(tracks) - len(singles)} album entries, {len(singles)} singles, "
          f"{len(audio_by_pcm)} PCM-unique Oggs, {len(album_blocks) + len(source_blocks)} items, {len(sounds)} sounds")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, required=True)
    parser.add_argument("--template", type=Path, help="Source mod directory containing 42/mod.info and runtime scripts")
    parser.add_argument("--output", type=Path, required=True, help="New directory for the generated local mod contents")
    args = parser.parse_args()
    source, output = args.source.resolve(), args.output.resolve()
    if output.is_relative_to(source):
        parser.error("Output must be outside the Workshop source directory")
    if output.exists():
        parser.error(f"Output directory already exists: {output}")
    template = args.template and args.template.resolve()
    if template and (not (template / "42/mod.info").is_file() or output.is_relative_to(template)):
        parser.error("Template must contain 42/mod.info and be outside the output tree")
    releases, singles, icons = load_upstream(source)
    output.parent.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(prefix=".sqbocchi-", dir=output.parent) as temp:
        staged = Path(temp) / "generated"
        if template:
            shutil.copytree(template, staged)
        write_package(source, staged, releases, singles, icons)
        if output.exists():
            raise FileExistsError(output)
        staged.rename(output)
    print(output)


if __name__ == "__main__":
    main()
