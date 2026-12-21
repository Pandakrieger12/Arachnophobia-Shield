"""One strict version grammar for the tag, package, release notes and UI."""
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
TOC = "ArachnophobiaShield/ArachnophobiaShield_Forever.toc"
NUMBER = r"(?:0|[1-9][0-9]*)"
VERSION = rf"{NUMBER}\.{NUMBER}\.{NUMBER}(?:-(?:alpha|beta)\.[1-9][0-9]*)?"


def channel(version):
    if not re.fullmatch(VERSION, version) or len(version) > 50:
        raise ValueError("Expected X.Y.Z, X.Y.Z-alpha.N or X.Y.Z-beta.N")
    return version.partition("-")[2].partition(".")[0] or "release"


def toc_version(toc):
    matches = re.findall(r"^## Version: (.+)$", toc, re.M)
    if len(matches) != 1:
        raise ValueError("Expected one addon version in the TOC")
    channel(matches[0])
    return matches[0]


def notes(version, root=ROOT):
    channel(version)
    source = (root / "CHANGELOG.md").read_text(encoding="utf-8")
    headings = list(re.finditer(r"^## (.+)$", source, re.M))
    sections = [source[m.end():headings[i+1].start() if i+1 < len(headings) else None].strip()
                for i, m in enumerate(headings)
                if re.fullmatch(re.escape(version) + r"(?: — [0-9]{4}-[0-9]{2}-[0-9]{2})?", m[1])]
    if len(sections) != 1 or not sections[0]:
        raise ValueError("Add exactly one nonempty English changelog section for this version")
    if any(v != version for v in re.findall(r"ArachnophobiaShield-(\S+?)-Forever\.zip", sections[0])):
        raise ValueError("Wrong installer version in changelog")
    return sections[0]


def sync(version, root=ROOT):
    """Update version-bearing fields only. Leave historical entries untouched."""
    notes(version, root)
    edits = {}
    for rel, prefix, count in [
        (TOC, r"^## Version: ", 1),
        ("ArachnophobiaShield/Panel.lua", r'W O W   F O R E V E R     /     ', 1),
        ("preview/index.html", r"WOW FOREVER　/　", 1),
        ("README.md", r"Interface 16001 · Addon ", 1),
        ("README.md", r"ArachnophobiaShield-(?=[^\s]*?-Forever\.zip)", 3),
    ]:
        path = root / rel
        text = edits[path] if path in edits else path.read_text(encoding="utf-8")
        updated, n = re.subn(f"({prefix}){VERSION}", lambda m: m[1]+version, text, flags=re.M)
        if n != count:
            raise ValueError(f"Unexpected version field count in {rel}")
        edits[path] = updated
    for path, text in edits.items():
        path.write_text(text, encoding="utf-8", newline="\n")


if __name__ == "__main__":
    import sys
    sync(sys.argv[1])
