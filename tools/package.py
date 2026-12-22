"""Build the install ZIP from an explicit manifest and test the extracted addon."""
import hashlib
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile
from versions import toc_version

ROOT = Path(__file__).resolve().parents[1]
ADDON = ROOT / "ArachnophobiaShield"
TOC = ADDON / "ArachnophobiaShield_Forever.toc"
OUT = ROOT / "dist"


def manifest():
    toc = TOC.read_text(encoding="utf-8")
    version = toc_version(toc)
    modules = [line.strip() for line in toc.splitlines() if line.endswith(".lua")]
    if not modules or any(not re.fullmatch(r"[A-Za-z0-9_]+\.lua", n) for n in modules):
        raise ValueError("Check TOC module paths before packaging")
    paths = [TOC, ADDON / "Bindings.xml", *(ADDON / n for n in modules)]
    paths.extend(ADDON / "Media" / n for n in (
        "Dew.tga", "Hare.tga", "Ward.tga", "Text3.tga", "Text4.tga", "Text6.tga",
        *(tone+level+".ogg" for tone in ("Drop","Bloom","Rest") for level in ("","1","2"))
    ))
    entries = {p.relative_to(ROOT).as_posix(): p for p in paths}
    for name in (
        "README.md", "LICENSE", "THIRD_PARTY.md", "CHANGELOG.md",
        "licenses/Classic-DB/LICENSE.md", "docs/English.md", "docs/Handbuch.md",
        "docs/Technik.md", "docs/Testbericht.md", "docs/NPC.csv", "docs/Sounds.csv"
    ):
        entries[f"{ADDON.name}/{name}"] = ROOT / name
    for p in entries.values():
        if p.is_symlink() or not p.resolve().is_relative_to(ROOT):
            raise ValueError(f"Unexpected symlink or external file: {p.name}")
    return version, entries


def contents(path):
    if path == ROOT / "README.md":
        text = path.read_text(encoding="utf-8")
        return re.sub(r"<!-- repository-only -->.*?<!-- /repository-only -->\n",
                      "", text, flags=re.S).rstrip().encode("utf-8") + b"\n"
    return path.read_bytes()


def build():
    if not __debug__:
        raise RuntimeError("Enable assertions for release testing")
    version, entries = manifest()
    OUT.mkdir(exist_ok=True)
    name = f"{ADDON.name}-{version}-Forever.zip"
    with tempfile.TemporaryDirectory(dir=OUT) as work:
        staging = Path(work)
        archive = staging / name
        with zipfile.ZipFile(archive, "w") as z:
            for dest, path in sorted(entries.items()):
                info = zipfile.ZipInfo(dest)
                info.external_attr = 0o100644 << 16
                z.writestr(info, contents(path), compress_type=zipfile.ZIP_DEFLATED)
        with zipfile.ZipFile(archive) as z:
            assert z.testzip() is None and sorted(z.namelist()) == sorted(entries)
            z.extractall(staging)
        for dest, path in entries.items():
            assert contents(path) == (staging / dest).read_bytes()
        shutil.copytree(ROOT / "tests", staging / "tests")
        shutil.copytree(staging / ADDON.name / "docs", staging / "docs")
        subprocess.run([sys.executable, str(staging / "tests/run.py")], check=True, cwd=staging)
        digest = hashlib.sha256(archive.read_bytes()).hexdigest()
        archive.replace(OUT / name)
        (OUT / (name + ".sha256")).write_text(f"{digest}  {name}\n", encoding="ascii", newline="\n")
    print(name, len(entries), "files", digest)


if __name__ == "__main__":
    build()
