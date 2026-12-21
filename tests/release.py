"""Offline publication checks for the checkout and the packaged addon."""
from hashlib import sha256
from pathlib import Path
import re
from tempfile import TemporaryDirectory
from zipfile import ZipFile

root = Path(__file__).resolve().parents[1]
folder = "ArachnophobiaShield"
toc = (root / folder / f"{folder}_Forever.toc").read_text(encoding="utf-8")
version = re.search(r"^## Version: ([0-9.]+(?:-(?:alpha|beta)\.[1-9][0-9]*)?)$", toc, re.M)[1]
name = f"{folder}-{version}-Forever.zip"
archive = root / "dist" / name
digest = sha256(archive.read_bytes()).hexdigest()
assert (archive.with_suffix(".zip.sha256")).read_text().split() == [digest, name]
for relative in ("README.md", "CHANGELOG.md", f"{folder}/Panel.lua", "preview/index.html", "dist/Vorschau.html"):
    assert version in (root / relative).read_text(encoding="utf-8"), relative
assert (root / ".cursor/rules/forever.mdc").is_file()
assert "All Rights Reserved" in (root / "LICENSE").read_text(encoding="utf-8")


def links(base):
    for doc in [*base.glob("*.md"), *(base / "docs").glob("*.md")]:
        for link in re.findall(r"\]\(([^)]+)\)", doc.read_text(encoding="utf-8")):
            if "://" not in link and not link.startswith("#"):
                dest = (doc.parent / link.split("#")[0]).resolve()
                assert dest.is_relative_to(base.resolve()) and dest.exists(), (doc, link)


links(root)
with TemporaryDirectory() as work, ZipFile(archive) as z:
    assert z.testzip() is None
    for entry in z.namelist():
        assert entry.startswith(folder + "/") and ".." not in entry and "Custom_" not in entry
    z.extractall(work)
    installed = Path(work) / folder
    for relative in ("README.md", "LICENSE", "THIRD_PARTY.md", "CHANGELOG.md"):
        assert (installed / relative).is_file()
    for path in installed.rglob("*"):
        if path.is_file() and path.name != "README.md":
            rel = path.relative_to(installed)
            source = root / folder / rel if path.suffix in {".lua",".xml",".toc",".tga",".ogg"} else root / rel
            assert path.read_bytes() == source.read_bytes(), rel
    links(installed)
print(f"v{version} release ZIP, checksum, documentation and local links OK")
