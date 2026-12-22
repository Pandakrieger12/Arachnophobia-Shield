"""Probe the Retail model substitution path in actual DB2 exports.

Run directly with Python. Exit 2 means no matching Forever data for the
reference displays. Even a match requires visual verification in the client.
"""
import csv
import subprocess
from pathlib import Path
from tempfile import TemporaryDirectory


RETAIL = "12.1.7.71586"
FOREVER = "1.60.1.71542"
MODE = 441437
# IDs of display records shared by both builds, not unit IDs.
PROBES = {366: 63, 368: 30}


def rows(build, table, *fields):
    with TemporaryDirectory() as work:
        path = Path(work) / "data.csv"
        url = f"https://wago.tools/db2/{table}/csv?build={build}"
        subprocess.run(["curl", "-fsSL", "--max-time", "90", "-o", str(path), url], check=True)
        with path.open(encoding="utf-8-sig", newline="") as stream:
            data = csv.DictReader(stream, strict=True)
            if not {"ID", *fields}.issubset(data.fieldnames or []):
                raise ValueError(f"Unexpected {table} schema for {build}")
            count = 0
            for row in data:
                count += 1
                yield row
            if not count:
                raise ValueError(f"Empty {table} for {build}")


def probe(build):
    spell = next((r["Name_lang"] for r in rows(build, "SpellName", "Name_lang")
                  if int(r["ID"]) == MODE), None)
    conditions = {int(r["ID"]) for r in rows(build, "PlayerCondition", "AuraSpellID_0")
                  if any(v == str(MODE) for k, v in r.items() if k.startswith("AuraSpellID_"))}
    models = {int(r["ID"]): int(r["FileDataID"])
              for r in rows(build, "CreatureModelData", "FileDataID")}
    replacements = {int(r["ID"]): (int(r["PlayerConditionID"]), int(r["CreatureModelDataID"]))
                    for r in rows(build, "ConditionalCreatureModelData", "PlayerConditionID",
                                  "CreatureModelDataID")}
    displays = {}
    links = {}
    for r in rows(build, "CreatureDisplayInfo", "ConditionalCreatureModelID", "ModelID"):
        display, model, key = int(r["ID"]), int(r["ModelID"]), int(r["ConditionalCreatureModelID"])
        if display in displays:
            raise ValueError(f"Duplicate display {display}")
        displays[display] = model
        if key:
            condition, target = replacements[key]
            links[display] = (key, condition, target)
    matches = {d for d, (_, condition, target) in links.items()
               if spell and condition in conditions and models[target] != models[displays[d]]}
    print(f"{build}  spell {MODE} = {spell!r}  displays = {len(displays)}  "
          f"conditional = {len(links)}  distinct-file links referencing the aura = {len(matches)}")
    for display, expected in PROBES.items():
        if displays[display] != expected:
            raise ValueError(f"Display {display} changed base model. Review the probe.")
        print(f"  display {display}, base model {expected}, file {models[expected]}, "
              f"(conditional ID, condition, alternative model) = {links.get(display)}")
    return matches


if __name__ == "__main__":
    if not PROBES.keys() <= probe(RETAIL):
        raise RuntimeError("Retail positive control failed. No conclusion for Forever.")
    if not PROBES.keys() <= probe(FOREVER):
        print("Retail path incomplete for the Forever probes. No rendering test performed.")
        raise SystemExit(2)
    print("Candidate mappings found. Inspect conditions and test in the game client.")
