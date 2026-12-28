# Arachnophobia Shield development guide

This repository targets WoW Forever 1.60.1, Interface 16001, on the Camelot client. Read the user-facing limitations in [README.md](README.md) before changing any protection claim. The runtime has no third-party library dependency.

## Architecture

The TOC in `ArachnophobiaShield/` determines load order. Lua files share a private table through `local name, A = ...`. The only persistent state is the account-wide `ArachnophobiaShieldDB`.

| Component | Responsibility |
| --- | --- |
| Locale.lua | Six aligned translations, bindings and version history. Regenerate Labels.lua and text atlases with tools/labels.py after editing. |
| Data.lua | Generated category arrays. Edit docs/NPC.csv or docs/Sounds.csv and regenerate with tools/data.py. |
| Settings.lua | Defaults, bounds, saved-state validation, guarded reads and explicit CVar toggles. |
| Detection.lua | Player mount auras, identity restrictions, then NPC overrides, ID index, family and optional name matching. |
| Audio.lua | Global file mute requests, recorded ownership and rate-limited event cues. |
| Visual.lua | Configurable UI-scale safety margin, one reusable frame per native plate, portrait overlays, optional full-screen covers and independent emergency layer. |
| Panel.lua and Bindings.xml | Pooled settings UI, draft wizard, history, feedback, calibration, minimap, slash commands and unbound shortcuts. WoW loads the binding file separately. |
| Core.lua | Event registration, active unit tokens, teardown and rescan across combat and zone changes. |

The browser demonstration in `preview/` is a separate simulation. The offline version and release archives are in `dist/`. The `tests/` and `tools/` directories run outside WoW. The Lua suite exercises the actual addon modules through public-API mocks.

Theme.lua paints both settings and safety screens. The text atlases use pre-shaped Arabic, Devanagari and Chinese labels. Keep their source strings in Locale.lua. Run `python tools/scenes.py` before rebuilding the offline preview.

## Invariants

- Never place a world mask at a remembered coordinate, on the personal plate or at screen center. Keep corpse checks limited to current public identities. Manual distance limits apply only when the game reports a checked distance.
- Keep visual and sound filtering independent. Do not send diagnostics or persist report text. Wizard edits use a draft until Save. Keep migration tests for existing profiles.


- Use Lua 5.1 syntax and public Forever APIs. Respect forbidden frames, protected actions and secret values. Never compare, stringify or cache a secret. Keep CVars opt-in, read back changes and avoid writes during combat.
- Masks are UI layers. The native CVar and conditional model coverage are separate questions. Do not claim complete protection or a verified 3D swap.
- Release old associations before recycling a plate token. Batch delayed ownership retries and revalidate the GUID. Plate removal alone is never death evidence. Count tokens separately from unique NPCs. Do not introduce permanent frame polling for plate position. Mouseover expiry and minimap dragging are deliberately bounded.
- Keep emergency cover available independently of ordinary filters. Avoid accidental dismissal. Ensure all new demonstrations use neutral imagery.
- Mute FileDataIDs, never SoundKitIDs. Release only entries recorded by the addon. Preserve the warning about other users of shared files.
- Keep example credentials, custom recordings, SavedVariables and machine-local paths out of source, logs and archives.

## Validation and open work

See [CONTRIBUTING.md](CONTRIBUTING.md) for setup. Run `python tests/run.py` after runtime changes and `python tools/package.py` and `python tests/release.py` for archive validation. Run `python tests/api.py` and `python tools/data.py --verify` when revising API or game data. Check `git diff` after generation. Keep the release ZIP, checksum, release notes and TOC aligned.

The [client checklist](docs/Testbericht.md) is still open. Prioritize a trusted tester's report on combat restrictions and reloads, stacked plates at multiple camera distances, portrait replacement addons, the native switch in isolation, and audio spillover to other creatures. Record the exact build and locale. Keep custom mount IDs opt-in until mappings are verified. No simulated test constitutes a client sign-off.

## Release automation

Use the version grammar and English changelog contract in `tools/versions.py`. The workflow runs on a reviewed version tag or an explicit manual dispatch. The default manual mode is test. Run `python -m unittest discover -s tests -p 'test_*.py'` for offline deployment checks. Preserve the no-redirect policy for authenticated calls and keep tokens confined to the deployment step. A positive CurseForge file ID confirms acceptance. Only report public availability after verification. Never repeat a POST for an unresolved reservation on the separate curseforge-records branch. See the README recovery procedure.
