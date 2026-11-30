"""Build the independent B42.22.2 firearm weight extension with the installed SDK."""
from argparse import ArgumentParser
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
import os
import shutil
import subprocess

MODULE = "SuQingMFSFirearmUpgradeWeight_4222"
HERE = Path(__file__).resolve().parent


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--game-root", type=Path, required=True)
    parser.add_argument("--javac", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=False)

    classes = output / "classes"
    classes.mkdir()
    libraries = os.pathsep.join(str(args.game_root.resolve() / name)
                                for name in ("projectzomboid.jar", "ZombieBuddy.jar"))
    sources = sorted((HERE / "source/suqingfirearmupgradeweight").glob("*.java"))
    subprocess.run([str(args.javac.resolve()), "--release", "25", "-encoding", "UTF-8",
                    "-cp", libraries, "-d", str(classes), *map(str, sources)], check=True, timeout=60)

    source = HERE.parents[1] / "src" / MODULE
    package = output / MODULE / "42"
    package.mkdir(parents=True)
    shutil.copy2(source / "42/mod.info", package)
    jar = package / "media/java/client/SuQingMFSFirearmUpgradeWeight.jar"
    jar.parent.mkdir(parents=True)
    with ZipFile(jar, "x", compression=ZIP_DEFLATED) as archive:
        for compiled in sorted(classes.rglob("*.class")):
            entry = ZipInfo(compiled.relative_to(classes).as_posix(), (2026, 11, 22, 0, 0, 0))
            archive.writestr(entry, compiled.read_bytes(), compress_type=ZIP_DEFLATED)
    print(jar)


if __name__ == "__main__":
    main()
