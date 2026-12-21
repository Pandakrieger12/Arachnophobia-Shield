# Changelog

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
