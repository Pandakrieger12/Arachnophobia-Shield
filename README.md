# Arachnophobia Shield · WoW Forever

**Version 1.0.0 · WoW Forever 1.60.1 · Interface 16001 · Deutsch / English**

Das Addon verdeckt erkannte Kreaturen mit einem Motiv, das an ihrer Namensplakette hängt. Es deckt Blizzard-Porträts ab, schaltet ausgewählte Geräuschdateien stumm und bietet einen manuellen Sichtschutz. Es enthält keine Abbildungen von Spinnen.

**Es bleibt ein Risiko sichtbarer Modelle und hörbarer Geräusche.** Die Masken sind zweidimensional. Die Spielfigur bewegt sich auch bei verdeckter Sicht weiter. Das Addon wurde mit Lua und simulierten Spielereignissen getestet. Eine Abnahme im laufenden Spiel steht aus. Wer empfindlich auf die Darstellung reagiert, sollte die Einrichtung und den ersten Praxistest einer vertrauten Person überlassen.

<!-- gitlab-only -->
## Download und Vorschau

[Installations-ZIP für Forever](dist/ArachnophobiaShield-1.0.0-Forever.zip) · [SHA-256](dist/ArachnophobiaShield-1.0.0-Forever.zip.sha256) · [Interaktive Vorschau herunterladen](dist/Vorschau.html)

Die HTML-Datei lokal im Browser öffnen. Sie enthält alle drei Motive und Klangbeispiele. Das Menü bildet die deutsche Addon-Oberfläche nach. Die Beispielwerte kommen aus der Vorschau. Es gibt keine Verbindung zu WoW. Über **Darstellung → Vorschau → Öffnen** lassen sich Breite und Höhe an einer einzelnen Plakette ausprobieren.

![Nachbildung des Menüs mit Tautropfen, Hase und Rune unter vereinfachten Namensplaketten](preview/Vorschau.png)

Die Vorschau lässt sich mit Node.js 24 über `node tools/preview.mjs` aus der [HTML-Vorlage](preview/index.html) und den Addon-Medien neu bauen. Das Installationsarchiv enthält nur das Addon und seine Dokumentation.

<!-- /gitlab-only -->
## Installation

1. WoW vollständig beenden. Im Battle.net-Launcher den Installationsordner der Forever-Version öffnen.
2. Das Installationsarchiv direkt in `World of Warcraft\_forever_\Interface\AddOns\` entpacken. Falls erforderlich die Verzeichnisse anlegen.
3. Der Pfad muss auf `AddOns\ArachnophobiaShield\ArachnophobiaShield_Forever.toc` enden. Bei einer doppelten Ordnerebene den inneren Ordner verschieben.
4. Im Addon-Menü von Forever **Arachnophobia Shield** aktivieren. Es werden keine Bibliotheken oder anderen Addons benötigt.

## Vor dem ersten Ausflug

- An einem vertrauten Ort **/ash** eingeben. Unter **Schutz** die Gegnerplaketten und die dauerhafte Anzeige prüfen. Diese Spieloptionen können anfangs ausgeschaltet sein. Das Addon ändert sie nur auf Klick.
- Unter **Optionen → Tastaturbelegung → Arachnophobia Shield** den **Notfallschutz** auf eine leicht erreichbare freie Taste legen. Er wird ohne Standardtaste ausgeliefert, damit keine bestehende Belegung überschrieben wird. Aktivieren und Aufheben vorab testen.
- Unter **Darstellung → Vorschau** Motiv, Breite und Höhe prüfen. Für mehr Schutz beim Zielwechsel „Diese Porträts durchgehend abdecken“ aktivieren. Bei Bedarf „Spielwelt bei jedem Treffer abdecken“ testen. Dabei können wichtige Kampfhinweise verdeckt werden.
- Unter **Diagnose** prüfen, ob die Audio-API verfügbar ist. Im Ausgangszustand fordert das Addon die Stummschaltung von 63 Dateien an. Eine erfolgreiche Anforderung ist kein Hörtest.

**Im Notfall** die belegte Taste, einen Rechtsklick auf das Minimap-Schild oder `/ash panic` verwenden. Zum Zurückkehren die Taste erneut drücken, den Befehl wiederholen oder „Spiel wieder anzeigen“ anklicken. Auch bei deaktivierten Filtern verfügbar. Die WoW-Oberfläche muss eingeblendet und funktionsfähig sein.

## Handbuch und Nachweise

- [Bedienung und Grenzen](docs/Handbuch.md)
- [English quick start and controls](docs/English.md)
- [Recherche, Datenherkunft und API-Grenzen](docs/Technik.md)
- [Testbericht mit Abnahmeplan](docs/Testbericht.md)
- [NPC-Liste](docs/NPC.csv) und [Audiodateien](docs/Sounds.csv)

Zum Entfernen zuerst `/ash off` verwenden, einen aktiven Notfallschutz aufheben, bei Bedarf manuell geänderte Spieloptionen zurückstellen und regulär ausloggen. Danach den Addon-Ordner entfernen. Bleiben Töne stumm, WoW vollständig neu starten und weitere Sound-Addons prüfen.
