# Contributing to Arachnophobia Shield

Use a harmless NPC or a simulated plate when demonstrating a change. Describe any potentially distressing content before linking to it. Leave character names, realm names, account files and tokens out of reports.

## Open in Cursor

Clone the project, open the repository root and keep the addon folder name unchanged. If the Cursor command-line launcher is installed, the last command opens the workspace. Otherwise select **File → Open Folder** in Cursor.

```sh
git clone https://github.com/Pandakrieger12/Arachnophobia-Shield.git
cd Arachnophobia-Shield
cursor .
```

[AGENTS.md](AGENTS.md) maps the modules and lists pending tests. The [Cursor rule](.cursor/rules/forever.mdc) applies to addon Lua files. No API key, account export or WoW installation is needed for offline development.

## Development environment

Use Python 3.14 with venv and pip for the tested configuration. Set up an isolated environment once. On Windows activate it with `.venv\Scripts\Activate.ps1` in PowerShell instead of the second command.

```sh
python3 -m venv .venv
. .venv/bin/activate
python -m pip install -r requirements-dev.txt
python tests/run.py
```

Lupa provides the Lua 5.1 runtime. The runner loads the TOC in order and runs the same suite with German and English stress tests plus nine locale scenarios. Add a regression test to [tests/suite.lua](tests/suite.lua) for changes to detection, mask reuse, sound ownership or event handling. Extend [tests/mock.lua](tests/mock.lua) only for behavior that the client exposes.

## Changing data or media

- Record an NPC ID or sound kit/file pair in the appropriate CSV under [docs](docs/). Include a source, build and uncertainty in your change description. Run `python tools/data.py` and review the diff of the generated Lua file.
- With curl and network access, `python tests/api.py` compares symbols to pinned Forever sources. `python tools/data.py --verify` checks DB2 relations and regenerates the data. A successful lookup cannot prove an encounter, model swap or audible result.
- The bundled media files are generated locally. For intentional media changes run `python -m pip install -r requirements-media.txt` and `python tools/media.py`. Ogg container bytes may vary across encoders. With Node.js 24, `node tools/preview.mjs` refreshes the browser icons and self-contained preview. Check layout in a desktop and narrow viewport. Refresh the simulated panels if the layout changed.
- Keep audio and imagery original or document permission and attribution. Do not copy client assets or vendor external database dumps.

## Submitting and releasing

1. Work on a short-lived branch. Keep changes focused and explain user-visible effects, limitations and the tests performed.
2. Run `python tests/run.py` and `python tools/package.py`. The latter runs the suite against the extracted ZIP and generates its SHA-256 file. Follow with `python tests/release.py` to check the checksum, files and local documentation links. Avoid Python's optimized mode because the harness uses assertions.
3. Review `git diff --check` and the staged file list. Scan the publication branch and release artifact. For example, use `gitleaks git --log-opts=main --redact` and `gitleaks dir --max-archive-depth=3 --redact .`. Keep credentials and user recordings out of every commit.
4. For a release, synchronize the TOC, panel, preview, README links and changelog version. Update all six translations, run `python tools/labels.py` with Pillow built with libraqm and `python tools/scenes.py` for previews and update the [manual test matrix](docs/Testbericht.md). Report pending in-game tests clearly.
5. Follow the [release workflow](README.md#automated-github-and-curseforge-releases). Either dispatch from main or push a version tag. Preserve the CurseForge receipt branch and check the job summary before any recovery.
