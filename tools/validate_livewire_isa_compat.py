"""Run the Live Wire / ISA patch against current upstream Lua and offline fixtures."""
from __future__ import annotations

import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile


REPO = Path(__file__).resolve().parents[1]
GAME = Path(os.environ.get("PZ_GAME_ROOT", "ProjectZomboid"))
JDK = Path(os.environ.get("JAVA_HOME", ".")) / "bin"
PATCH = REPO / "src/SuQingLiveWireISACompat_4221"
FIXTURE = REPO / "tests/livewire_isa_compat"


def literal(text):
    equals = "="
    while "]" + equals + "]" in text:
        equals += "="
    return "[" + equals + "[" + text + "]" + equals + "]"


def decode(path):
    return path.read_text(encoding="utf-8-sig")


def module_rows(roots):
    """Return names and paths in version/side precedence order."""
    for mod, version, root in roots:
        for base in (root, root.parent / "common"):
            lua = base / "media/lua"
            for side in ("server", "shared", "client"):
                for path in sorted((lua / side).rglob("*.lua")):
                    yield mod, version, root, path.relative_to(lua / side).with_suffix("").as_posix(), path, path.relative_to(base).as_posix()


def bundle(roots, game_version):
    rows = list(module_rows(roots))
    files = {path for _, _, _, _, path, _ in rows if path.is_relative_to(PATCH)}
    if not files:
        raise RuntimeError(f"No candidate Lua files under {PATCH}")
    code = ["Fixture = { modules = {}, sources = {}, readers = {}, mods = {}, compile = {} }",
            "Fixture.gameVersion = " + literal(game_version)]
    module_names = set()
    for mod, version, root, name, path, relative in rows:
        if name in module_names:
            continue
        module_names.add(name)
        code.append(f"Fixture.modules[ {literal(name)} ] = {literal(path.as_posix())}")
        source = decode(path)
        code.append(f"Fixture.sources[ {literal(path.as_posix())} ] = {literal(source)}")
        # The gate excludes non-ASCII Java char units. Standard Lua and Kahlua's
        # string.byte expose different units, so use the common ASCII projection.
        normalized = source.replace("\r\n", "\n").replace("\r", "\n")
        reader_source = "".join(char for char in normalized if 0 < ord(char) < 128)
        if normalized and not normalized.endswith("\n"):
            reader_source += "\n"
        code.append(f"Fixture.readers[ {literal(mod + '/' + relative)} ] = {literal(reader_source)}")
        if path in files:
            code.append(f"Fixture.compile[ {literal(name)} ] = true")
    for mod, version, root in roots:
        code.append(f"Fixture.mods[ {literal(mod)} ] = {{ version = {literal(version)}, directory = {literal(root.as_posix())} }}")
    code.append(decode(FIXTURE / "fixture.lua"))
    code.append(decode(FIXTURE / "cases.lua"))
    return "\n".join(code), files


def run(args, code):
    from lupa.lua51 import LuaRuntime

    lua = LuaRuntime(unpack_returned_tuples=True)
    lua_result = lua.execute(code)
    print(f"Lua 5.1: {lua_result}")
    javac = args.jdk_bin / "javac.exe"
    java = args.game_root / "jre64/bin/java.exe"
    jar = args.game_jar or args.game_root / "projectzomboid.jar"
    runner = REPO / "tests/cleanui/performance/KahluaValidation.java"
    with tempfile.TemporaryDirectory(prefix="sq-livewire-isa-", dir=args.work_root) as temp:
        work = Path(temp)
        subprocess.run([str(javac), "--release", "17", "-d", str(work), str(runner)],
                       cwd=work, check=True, timeout=60)
        shutil.copy2(args.game_root / "stdlib.lbc", work / "stdlib.lbc")
        shutil.copy2(args.game_root / "stdlib.lua", work / "stdlib.lua")
        fixture = work / "suite.lua"
        fixture.write_text(code, encoding="utf-8", errors="surrogateescape")
        engines = {"game Kahlua": (jar, work)}
        pzo = args.game_root / "pzopt/aot/pzopt.jar"
        if not args.stock_only and pzo.is_file():
            engines["PZO-first Kahlua"] = (pzo, jar, work)
        for engine, classpath in engines.items():
            completed = subprocess.run([str(java), f"-Duser.home={work}", "-cp", os.pathsep.join(map(str, classpath)),
                                        "KahluaValidation", str(fixture)], cwd=work, capture_output=True,
                                       text=True, encoding="utf-8", errors="replace", timeout=60)
            print(f"{engine}: {completed.stdout.strip()}")
            if completed.returncode:
                raise RuntimeError(completed.stderr.strip() or f"{engine} regression suite failed")
            if f"[true, {lua_result}]" not in completed.stdout:
                raise RuntimeError(f"{engine} and Lua 5.1 regression suite summaries differ")
    return lua_result, ["Lua 5.1", *engines]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--game-root", type=Path, default=GAME)
    parser.add_argument("--game-jar", type=Path, help="Use a verified standalone original engine JAR")
    parser.add_argument("--jdk-bin", type=Path, default=JDK)
    parser.add_argument("--livewire", type=Path, help="Path to the LiveWire version directory")
    parser.add_argument("--isa", type=Path, help="Path to the official ISA version directory")
    parser.add_argument("--portals", type=Path, default=Path.home() / "Zomboid/mods/SuQingPortals/42")
    parser.add_argument("--game-version", choices=("42.21.0", "42.22.2"), default="42.21.0",
                        help="Exact build reported by the original Core for the fixture")
    parser.add_argument("--stock-only", action="store_true", help="Skip the optional PZO Kahlua run")
    parser.add_argument("--work-root", type=Path, help="Place disposable validator files under this directory")
    parser.add_argument("--report", type=Path)
    args = parser.parse_args()
    workshop = args.game_root.parents[1] / "workshop/content/108600"
    livewire_root = args.livewire or workshop / "3821807453/mods/batman_LiveWire/42.21"

    def read_version(root):
        lines = decode(root / "mod.info").splitlines()
        return next((line.removeprefix("modversion=") for line in lines if line.startswith("modversion=")), None)

    wire_version = read_version(livewire_root)
    if wire_version not in ("1.7.2", "2.0.0", "2.0.1", "2.0.2", "2.0.3", "2.1.0", "2.1.1", "2.1.2", "2.1.3", "2.1.4", "2.1.5", "2.1.6", "2.1.8", "2.2.0", "2.2.1", "2.3.0", "2.3.1", "2.3.2"):
        parser.error(f"Expected a pinned LiveWire version, found {wire_version}")
    isa_root = args.isa or workshop / "3781944805/mods/ImmersiveSolarArrays/42"
    isa_version = read_version(isa_root)
    if isa_version not in ("1.2.15", "1.2.16"):
        parser.error(f"Expected a pinned ISA version, found {isa_version}")
    portals_version = read_version(args.portals)
    if portals_version not in ("0.1.4", "0.1.5", "0.1.6-rc.1", "0.1.6-rc.2", "0.1.6-rc.3", "0.1.6-rc.4", "0.1.6-rc.5", "0.1.6-rc.6", "0.1.6-rc.7", "0.1.6-rc.8", "0.1.6-rc.9", "0.1.6-rc.10", "0.1.6-rc.11", "0.1.6-rc.12", "0.1.6-rc.13", "0.1.6-rc.14", "0.1.6-rc.15", "0.1.6-rc.16", "0.1.6-rc.17", "0.1.6-rc.18", "0.1.6-rc.19"):
        parser.error(f"Expected a pinned SuQingPortals version, found {portals_version}")
    roots = [
        ("SuQingLiveWireISACompat_4221", "", PATCH / "42"),
        ("batman_LiveWire", wire_version, livewire_root),
        ("ISA", isa_version, isa_root),
        ("SuQingPortals", portals_version, args.portals),
    ]
    for mod, version, path in roots:
        info = (path / "mod.info").read_text(encoding="utf-8-sig").splitlines()
        if f"id={mod}" not in info or version and f"modversion={version}" not in info:
            raise RuntimeError(f"Unexpected mod metadata: {path}")
    code, files = bundle(roots, args.game_version)
    result, engines = run(args, code)
    report = {
        "result": "PASS",
        "engines": engines,
        "livewire_version": wire_version,
        "portals_version": portals_version,
        "isa_version": isa_version,
        "game_version": args.game_version,
        "game_jar_sha256": hashlib.sha256((args.game_jar or args.game_root / "projectzomboid.jar").read_bytes()).hexdigest(),
        "summary": result,
        "candidate_sha256": {path.relative_to(PATCH).as_posix(): hashlib.sha256(path.read_bytes()).hexdigest()
                             for path in sorted(files)},
    }
    if args.report:
        args.report.write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(report, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
