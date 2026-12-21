# Arachnophobia Shield

**World of Warcraft Forever 1.60.1 · Interface 16001 · Addon 1.0.0 · English and German**

Arachnophobia Shield covers selected creatures with a dewdrop, a hare or a rune attached to their nameplates. It can cover Blizzard portraits, mute selected sound files and place an opaque screen over the game on demand.

> **Partial protection.** The 3D models remain in the world. Distance, stacked or hidden nameplates, restricted data and camera movement can expose them. Sounds can still play. The game continues while the screen is covered. Automated tests use simulated game events. Live client verification is pending.

[Deutsche Anleitung](docs/Handbuch.md) · [English controls](docs/English.md) · [Test report](docs/Testbericht.md)

<!-- repository-only -->
## Downloads

[Installable ZIP](dist/ArachnophobiaShield-1.0.0-Forever.zip) · [SHA-256](dist/ArachnophobiaShield-1.0.0-Forever.zip.sha256) · [Offline preview](dist/Vorschau.html)

Download the HTML file and open it locally to explore the German interface with the original icons and audio cues. The preview uses sample values and contains no spider images.

![Simulated settings panel and three nameplate masks showing a dewdrop, a hare and a rune](preview/Vorschau.png)

<!-- /repository-only -->
## Install

1. Exit WoW. Download the file named `ArachnophobiaShield-1.0.0-Forever.zip`. GitHub's automatic source archives include the whole development tree.
2. Extract the installable ZIP into `World of Warcraft\_forever_\Interface\AddOns\`.
3. Check that the TOC is at `AddOns\ArachnophobiaShield\ArachnophobiaShield_Forever.toc`, with exactly one addon folder.
4. Enable **Arachnophobia Shield** on the Forever character screen. No additional addons are required.

## Set up before travelling

Open **/ash** in a familiar area. Check enemy nameplates and always-show settings under **Protection**. Those settings persist independently of the addon. The experimental native mode switch can only confirm its stored value. A model swap remains unverified.

Bind **Arachnophobia Shield → Emergency cover** in Key Bindings. Test the shortcut, right-click the minimap button or type **/ash panic**. Press the key again, use the same command or click **Return to game** to dismiss. The cover requires a visible, functioning UI. It remains available when the normal filters are off.

Calibrate mask size and vertical offset under **Visuals → Preview**. Try a temporary override on a familiar, harmless NPC. If seeing a creature could cause distress, ask a trusted person to check live coverage.

| Feature | What to expect |
| --- | --- |
| Detection | 185 indexed NPC IDs plus public family IDs, optional name matching and individual overrides. Optional scorpids and user-specified mount auras. |
| Visuals | Local masks, permanent or selective target, focus and pet portrait covers, center fallback and optional automatic full-world cover. |
| Sound | 73 identified files, 63 requested by default. File mutes affect all users of the same sound in the client. Optional tones use approximate events. |
| Diagnostics | `/ash diag` shows token counts, mute requests, API status and optional event timings. |

Use `/ash clear` to turn off the automatic full-world and center layers. Before removal, run `/ash off`, dismiss emergency cover, restore any game settings you changed and log out. Then remove the addon folder. Restart WoW if sounds stay muted.

## Development

The [technical notes](docs/Technik.md) explain model limitations, [creature IDs](docs/NPC.csv) and [sound mappings](docs/Sounds.csv). See the [changelog](CHANGELOG.md), [license](LICENSE) and [third-party notices](THIRD_PARTY.md).

<!-- repository-only -->
Clone this repository and open its root in Cursor. Start with [AGENTS.md](AGENTS.md) for the architecture and open work, and [CONTRIBUTING.md](CONTRIBUTING.md) for environment setup, tests and packaging. All developer tools run outside WoW.
<!-- /repository-only -->
