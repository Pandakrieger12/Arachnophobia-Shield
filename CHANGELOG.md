# Changelog

## 1.1.0-beta.2 — 2026-12-27

Test build for World of Warcraft Forever 1.60.1, Interface 16001.

- Add an adjustable safety margin. At the default 20% per side the mask uses UI scale independently of plate shrinkage. Set it to zero for the previous sizing.
- Recheck delayed nameplate assignments in batches for up to five passes. Retire queued work on removal and check the current owner on every attempt.
- Recheck target deaths, corpse flags and loot changes even when a plate disappears first. Optional full cover still requires a currently observed match with a readable identity.
- Add a WoW Forever theme and extend the local diagnostic report with zoom, plate limit, visible masks and dead matches.

### Test status

Offline simulations only for this build. Zoom, overlapping plates and corpses need a new client test. Creatures can remain visible. An addon cannot restore a lost world anchor or extend the client's nameplate range.

Extract `ArachnophobiaShield-1.1.0-beta.2-Forever.zip` into `World of Warcraft\_forever_\Interface\AddOns\`. Back up custom audio before updating.

## 1.1.0-beta.1 — 2026-12-22

Public test build for World of Warcraft Forever 1.60.1, Interface 16001.

- Removed the screen-center fallback. Check native plate ownership, the personal plate and camera state before attaching a mask.
- Recheck death, loot, GUID changes and despawns. Opt in to a full-screen cover for observed corpses without an anchor. Use `/ash clear` to turn automatic covers off.
- Select independent visual and audio filters. Adjust opacity, optional distance cap and bundled cue levels.
- Run `/ash setup` for guided setup. Choose from six languages and four themes. Open `/ash news` for history or `/ash feedback` for copyable links and a local report.
- Preserve existing profiles. The obsolete center setting has no effect.

### Test status

Offline Lua and packaging tests only. A trusted tester should verify live camera behavior, corpse visibility, combat, typography and audio. No world models are replaced. Missing or stacked plates can expose creatures. Shared sound files can affect other units. The game continues under full-screen covers.

Extract `ArachnophobiaShield-1.1.0-beta.1-Forever.zip` into `World of Warcraft\_forever_\Interface\AddOns\`. Back up custom audio before updating.

## 1.0.0 — 2026-12-21

Initial release for World of Warcraft Forever 1.60.1 (Interface 16001).

- Follow multiple nameplates with dewdrop, hare or rune masks. Adjust width and vertical offset in a harmless preview.
- Cover target, focus and pet portraits selectively or continuously. Toggle an independent emergency screen with a key binding, minimap button or `/ash panic`.
- Detect 185 indexed NPCs and public family IDs. Configure individual exceptions, mount auras and optional scorpids.
- Request file-level mutes for up to 73 sound files. Choose original audio, muted files, bundled cues or custom Ogg Vorbis cues.
- Configure the addon in English or German with account-wide settings. Inspect API availability and optional event timings via `/ash diag`.

### Verification and limitations

Offline Lua tests cover both locales and 40,000 simulated nameplate events per locale. Real-client coverage and sound playback still need verification. World models remain in place. Mask alignment can fail and shared audio files can affect other creatures. The game keeps running while covered.

### Installation

Extract `ArachnophobiaShield-1.0.0-Forever.zip` into `World of Warcraft\_forever_\Interface\AddOns\`. Enable the addon, open `/ash`, check nameplates and bind Emergency cover in a familiar area.
