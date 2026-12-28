# Arachnophobia Shield

> **Beta · Partial protection only.** This addon is still in development. WoW Forever limits what addons can hide. Spiders, including defeated ones, may remain visible and sounds may still play. Live client verification is pending.

**World of Warcraft Forever 1.60.1 · Interface 16001 · Addon 1.1.0-beta.2 · Test build · Six languages**

Arachnophobia Shield covers selected creatures with a dewdrop, a hare or a rune attached to their nameplates. It can cover Blizzard portraits, mute selected sound files and place an opaque screen over the game on demand.

[Deutsche Anleitung](docs/Handbuch.md) · [English controls](docs/English.md) · [Test report](docs/Testbericht.md)

<!-- repository-only -->
## Downloads

[Installable ZIP](dist/ArachnophobiaShield-1.1.0-beta.2-Forever.zip) · [SHA-256](dist/ArachnophobiaShield-1.1.0-beta.2-Forever.zip.sha256) · [Offline preview](dist/Vorschau.html)

Download the HTML file and open it locally to explore the German interface with the original icons and audio cues. The preview uses sample values and contains no spider images.

[**View all five spider-free previews**](preview/gallery/README.md)

[![Dewdrop, hare and rune masks on simulated nameplates](preview/gallery/01-masks.png)](preview/gallery/README.md)

[WoW Forever](preview/Forever.svg) · [Classic Fantasy](preview/News.svg) · [Modern Light](preview/Feedback.svg) · [High Contrast](preview/Contrast.svg)

<!-- /repository-only -->
## Important technical limitation

WoW Forever currently exposes no supported addon API to replace arbitrary creature models in the game world. Arachnophobia Shield uses the available nameplates, portraits and sound file controls. Even a defeated creature can be visible when the client removes its plate. Stacked plates, distance and camera movement can expose creatures. The game continues while covered. A positive native setting does not establish a model swap. Reliable native replacement remains our long-term goal. We will keep checking official API changes and alternative approaches.

## Install

1. Exit WoW. Download the file named `ArachnophobiaShield-1.1.0-beta.2-Forever.zip`. GitHub's automatic source archives include the whole development tree.
2. Extract the installable ZIP into `World of Warcraft\_forever_\Interface\AddOns\`.
3. Check that the TOC is at `AddOns\ArachnophobiaShield\ArachnophobiaShield_Forever.toc`, with exactly one addon folder.
4. Enable **Arachnophobia Shield** on the Forever character screen. No additional addons are required.

## Set up before travelling

The first-run guide offers visuals, audio, both or neither. Use **/ash setup** to revisit it. Only Save commits the draft. Existing installations retain their preferences and see the update history instead. **/ash news** reopens it. Turn off automatic announcements there.

Use Appearance to preview five themes including WoW Forever, set width, scale and font size, and switch between automatic language, English, German, Simplified Chinese, Hindi, Spanish and Arabic. Unknown locales use English. Complex text in panels uses pre-shaped graphics. Game-owned chat, tooltips and binding labels depend on the client's fonts.

Open **/ash** in a familiar area. Check enemy nameplates and always-show settings under **Protection**. Those settings persist independently of the addon. The experimental native mode switch can only confirm its stored value. A model swap remains unverified.

Bind **Arachnophobia Shield → Emergency cover** in Key Bindings. Test the shortcut, right-click the minimap button or type **/ash panic**. Press the key again, use the same command or click **Return to game** to dismiss. The cover requires a visible, functioning UI. It remains available when the normal filters are off.

Calibrate mask size and vertical offset under **Visual filter → Preview**. Try a temporary override on a familiar, harmless NPC. If seeing a creature could cause distress, ask a trusted person to check live coverage.

| Feature | What to expect |
| --- | --- |
| Detection | 185 indexed NPC IDs plus public family IDs, optional name matching and individual overrides. Optional scorpids and user-specified mount auras. |
| Visuals | Local masks, permanent or selective target, focus and pet portrait covers, optional full-screen cover on matches or observed unanchored corpses. |
| Sound | 73 identified files, 63 requested by default. File mutes affect all users of the same sound in the client. Optional tones use approximate events. |
| Diagnostics | `/ash diag` shows token counts, mute requests, API status and optional event timings. |

Automatic range uses every available native plate. A manual limit applies only to checked distances. No graphics setting is changed automatically. Masks follow plate movement. A safety margin of 20% per side is enabled by default. It keeps the mask at UI scale when plates shrink. Set the margin to zero to restore native scaling. Higher view distance cannot create a missing plate. No mask is drawn at a guessed player or screen position.

Use `/ash clear` to disable both automatic full-screen options. Before removal, run `/ash off`, dismiss emergency cover, restore any game settings you changed and log out. Then remove the addon folder. Restart WoW if sounds stay muted.

## Feedback

Use **/ash feedback** to copy links for [GitHub Issues](https://github.com/Pandakrieger12/Arachnophobia-Shield/issues) or [CurseForge](https://www.curseforge.com/wow/addons/arachnophobia-shield). Suggestions, technical leads and bug reports are welcome. Local diagnostics require a click and never transmit automatically. Review before sharing.

## Development

The [technical notes](docs/Technik.md) explain model limitations, [creature IDs](docs/NPC.csv) and [sound mappings](docs/Sounds.csv). See the [changelog](CHANGELOG.md), [license](LICENSE) and [third-party notices](THIRD_PARTY.md).

<!-- repository-only -->
Clone this repository and open its root in Cursor. Start with [AGENTS.md](AGENTS.md) for the architecture and open work, and [CONTRIBUTING.md](CONTRIBUTING.md) for environment setup, tests and packaging. All developer tools run outside WoW.
<!-- /repository-only -->

<!-- repository-only -->
## Automated GitHub and CurseForge releases

The [Release workflow](.github/workflows/release.yml) targets `Pandakrieger12/Arachnophobia-Shield` and CurseForge project **1892659**. It runs only for a manual dispatch from `main` or a version tag pointing at a commit on `main`. Ordinary branch pushes and pull requests do not start a release. Restrict permission to push version tags and review workflow and deployment code before merging it.

### One-time setup

1. Enable GitHub Actions for the repository. Allow the workflow to use the pinned checkout, setup-python and setup-node actions. The release job requests `contents: write` to manage GitHub Releases and maintain its separate receipt branch. Branch and tag protections must permit these writes.
2. In [CurseForge author settings](https://authors.curseforge.com/#/settings/api-tokens), generate an **Upload API** token for an account authorized to upload files for this project. A general catalog key is not sufficient.
3. Under **Settings → Secrets and variables → Actions**, configure the two repository entries below. Use the Secrets tab for the token and the Variables tab for the numeric ID. Never put the token into YAML, a workflow input, a URL, a log, or a checked-in file.

| Name | Location | Value |
| --- | --- | --- |
| `CURSEFORGE_API_TOKEN` | [Repository secret](https://github.com/Pandakrieger12/Arachnophobia-Shield/settings/secrets/actions) | Private CurseForge author upload token |
| `CURSEFORGE_PROJECT_ID` | [Repository variable](https://github.com/Pandakrieger12/Arachnophobia-Shield/settings/variables/actions) | `1892659` |
| `GITHUB_TOKEN` | Automatic | GitHub supplies the job token. No personal access token is required for releases. |

4. Open [Actions → Release](https://github.com/Pandakrieger12/Arachnophobia-Shield/actions/workflows/release.yml), choose **Run workflow**, select `main`, enter the addon version **without** the leading v and run `check`. Inspect the summary. Catalog access verifies authentication and the game mapping. Upload permission is exercised only during a real upload.

### Prepare a version

Add exactly one English section to [CHANGELOG.md](CHANGELOG.md) using a level-two heading such as `## 1.1.0-beta.1 — 2026-12-22`. Its body up to the next level-two heading becomes the Markdown release notes on both services. Keep previous sections intact. The section must be nonempty and any installer filename in it must match the new version.

| Addon version | Tag | GitHub | CurseForge |
| --- | --- | --- | --- |
| `1.1.0-alpha.1` | `v1.1.0-alpha.1` | Prerelease | alpha |
| `1.1.0-beta.1` | `v1.1.0-beta.1` | Prerelease | beta |
| `1.1.0` | `v1.1.0` | Latest stable | release |

The first Phase 3 beta was published separately to GitHub and CurseForge. Only its tag, `v1.1.0-beta.1`, is excluded from automatic deployment. Subsequent beta tags trigger the normal workflow.

Choose **one** trigger. Use the manual form described above or push a reviewed version tag, for example `git tag v1.1.0-beta.2` followed by `git push origin refs/tags/v1.1.0-beta.2` from a GitHub clone. In a checkout with multiple remotes, select the GitHub remote explicitly. Tag pushes publish immediately after successful checks.

| Manual mode | Effect |
| --- | --- |
| `test` (default) | Synchronize, run tests and build locally on the runner. No deployment requests. |
| `check` | Also resolve the live Forever catalog. No releases or file uploads. |
| `publish` | Publish verified ZIP and SHA-256 assets to GitHub, then upload the ZIP to CurseForge. |
| `existing` | Backfill CurseForge from an already published GitHub release. Compare its asset digests, checksum, manifest and runtime files with the tested build. Keep the published ZIP unchanged. |

For a new version, the workflow synchronizes the TOC, in-game panel, README and preview in the runner workspace. It regenerates the data and checks for drift, runs the Lua and deployment suites, tests the extracted package and verifies local documentation links. It never pushes generated changes back to main. To keep the source snapshot and preview current, run the following from the root before tagging, then review and commit the relevant files. Use the [development setup](CONTRIBUTING.md) and substitute the intended version.

```sh
python tools/versions.py 1.1.0-beta.2
node tools/preview.mjs
python -m unittest discover -s tests -p 'test_*.py'
python tests/run.py
python tools/package.py
python tests/release.py
```

### Compatibility and verification

The client targets Forever **1.60.1** with interface **16001**. The uploader requests the WoW catalog at `https://wow.curseforge.com/api/game/version-types` and `/api/game/versions`. It selects the unique WoW Forever type and exact patch, with no fallback to another game flavor or a nearby release. Check [the game test report](docs/Testbericht.md) before extending support. Catalog and Lua checks cannot establish behavior in a running client.

The [official upload API](https://support.curseforge.com/support/solutions/articles/9000197321-curseforge-upload-api) receives a multipart request at `https://wow.curseforge.com/api/projects/1892659/upload-file` with `metadata`, `file` and the `X-Api-Token` header. The job summary lists the resolved IDs, release link and returned file ID. Acceptance requires a positive integer ID. A separate anonymous download check compares the CDN bytes with the uploaded ZIP. If that check fails, public availability and moderation remain unconfirmed. See the [author dashboard](https://authors.curseforge.com/#/projects/1892659/files) for review status. Approval time is controlled by CurseForge.

### Safe retries

A concurrency group serializes a version's tag and manual runs. The job also atomically creates `uploads/<version>.json` on the separate `curseforge-records` branch before sending the file. Preserve that branch. Records contain the project, version, release type, SHA-256, game version ID, workflow run and upload state. They contain no credentials.

- An **accepted** record reuses the saved file ID and checks availability again. A different checksum or project stops the run. Published GitHub assets are never overwritten.
- A **reserved** record means the request may have reached CurseForge. There is no automatic POST retry. Inspect the original job summary and author dashboard. If the file exists, verify its version and bytes, then update the record on that branch to `"state": "accepted"` with the numeric `file_id`, preserving all other fields. If the service definitively rejected the request and no file exists, remove that one reservation after correcting the cause. Run `existing` to finish an already published GitHub version.
- Files uploaded outside this workflow have no automatic receipt. Check for previous manual uploads before backfilling. Never remove a reservation just because a file is still awaiting review.
- Replace a revoked or expired token in GitHub Secrets. Do not copy secret values or raw network responses into bug reports.
<!-- /repository-only -->
