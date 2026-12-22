# Third-party notices and scope

The [project notice](LICENSE) follows the author's CurseForge selection of **All Rights Reserved** for the original work. The separate [CurseForge distribution setting](https://support.curseforge.com/support/solutions/articles/9000207877-project-distribution-toggle) allows third-party delivery through its API. GitHub's [terms for public repositories](https://docs.github.com/en/site-policy/github-terms/github-terms-of-service#d-user-generated-content) also apply. Source visibility does not imply a general open-source license.

## Runtime and assets

The release uses WoW's built-in UI APIs. It bundles no third-party Lua library, other addon code, game models or Blizzard sound recordings. The three emblems and three notification tones are created by the project's media generator. The browser preview uses those same assets. The release is free and the Lua is readable, in line with [Blizzard's UI Add-On Development Policy](https://us.forums.blizzard.com/en/wow/t/ui-add-on-development-policy/24534).

World of Warcraft and related names and materials belong to Blizzard Entertainment or their respective rights holders. This independent project is unaffiliated with Blizzard.

## Data provenance

The [technical notes](docs/Technik.md) document the selection of individual IDs, names, model references and file paths. The two CSVs are the editable input for the generated Lua tables.

- [CMaNGOS Classic-DB](https://github.com/cmangos/classic-db) provided historical NPC and display ID leads. [QuestieDB Forever](https://www.curseforge.com/wow/addons/questiedb) provided additional candidates. Both projects declare GPLv3. Their source and database dumps are not included. Candidate IDs were checked against Forever tooltips and model tables where available. We retain the [upstream GPLv3 text](licenses/Classic-DB/LICENSE.md) and refer to [Classic-DB's copyright notice](https://github.com/cmangos/classic-db/blob/master/COPYRIGHT.md). Any rights in upstream material remain under its own terms.
- [Wago DB2](https://wago.tools/db2), [Wowhead Forever](https://www.wowhead.com/forever) and the [community listfile](https://github.com/wowdev/wow-listfile) were consulted for game identifiers, tooltip names and path checks. The project claims no ownership of Blizzard's data or any upstream database.
- [BlizzardInterfaceResources](https://github.com/Ketho/BlizzardInterfaceResources) and [wow-ui-source](https://github.com/Gethe/wow-ui-source) are reference sources for static API checks. No FrameXML implementation is bundled.

## Developer tools

Lupa, Python, Pillow, NumPy, SoundFile, Node.js and the local auditing tools run outside WoW. Their executables and dependency trees are excluded from the repository and release archive. The review found no bundled external runtime code requiring a different license for the original Lua. Reassess rights before adding code, artwork, audio or database extracts from other projects.

## Rendered labels

The panel includes rasterized translations rendered with [Noto Sans Arabic](https://github.com/google/fonts/tree/main/ofl/notosansarabic), [Noto Sans Devanagari](https://github.com/google/fonts/tree/main/ofl/notosansdevanagari) and [Noto Sans SC](https://github.com/google/fonts/tree/main/ofl/notosanssc). The build uses Pillow with libraqm. The fonts are available under the SIL Open Font License 1.1. No font files are distributed in this project.
