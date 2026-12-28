# Testbericht · 1.1.0-beta.2 · 27.12.2026

**Stand** — Automatisierte Lua-Tests und statische Datenprüfungen erfolgreich. Kein WoW-Spielclient in der Arbeitsumgebung. Die folgende Abnahme im echten Client bleibt erforderlich.

## Schwerpunkt für den erneuten Clienttest

An einer harmlosen Einheit mit sichtbarer Plakette 0 % und 20 % Schutzrand bei gleichem Zoom vergleichen. Eine Gruppe zunächst mit getrennten und dann mit überlappenden Plaketten testen. Beim Tod die Plakette, das aktuelle Ziel und den optionalen Leichenvollschutz getrennt prüfen. Anschließend plündern, Ziel und Mausziel lösen und die Zielregel zurückstellen. Eine verschwundene Plakette darf kein frei schwebendes Bild hinterlassen. Ohne beobachtete Einheit kann auch der automatische Vollschutz enden.

Die neuen Simulationen prüfen unter anderem 80 verspätete Zuweisungen mit einem gemeinsamen Timer, darunter einen Besitzerwechsel, die Reihenfolge Entfernung vor Tod, verzögert gemeldete Leichen und das Entziehen einer Regel. Sie prüfen keine Bilddeckung in der Spielwelt.

## Automatisierte Prüfungen

Die Testumgebung lädt die zehn Lua-Module in TOC-Reihenfolge mit Lua 5.1 über Lupa 2.9. Sie ersetzt die WoW-Umgebung durch simulierte Frames, Ereignisse, Einheiten, CVars und Audiocalls. Die Testdaten enthalten harmlose Platzhalter für geheime Werte. Sie simulieren keine echte Sicherheitsgrenze.

| Bereich | Ergebnis |
|---|---|
| deDE und enUS | Je 254 gezählte Prüfungen bestanden, darunter alle 185 Datenbankeinträge pro Sprache. Zusätzliche Prüfungen im Python-Runner. |
| Erkennung | ID, Familie, GUID, Namen, fremde Spieler, Begleiter, Reittier-Aura, eigene Ein- und Ausschlüsse, eingeschränkte Werte und fehlerhafte Optionen geprüft. |
| Anzeige | Mehrere Gegner, Plakettenwechsel, verbotene Frames, versteckte Eltern, Bossgröße, Zielwechsel, dauerhafte Porträts, verschwundenes Mausziel, Notfall- und Automatikschutz geprüft. |
| Einstellungen | Alle neun Menüpunkte aufgerufen, Minimap-Ziehen, Vorschau, Spieloptionen und Kampfsperre geprüft. |
| Audio | 63 Standard- und 73 mögliche Dateisperren, Freigabe, einzelne fehlerhafte Sperre, Original, eigene Datei, Signalabstand, Treffer, öffentliche und gesperrte Todesereignisse geprüft. Kein realer Hörtest. |
| Lebenszyklus | Kampf- und Gebietswechsel sowie neue Lua-Laufzeiten mit übertragenen Einstellungen für Reload, Charakterwechsel und Neustart geprüft. |
| Kompatibilität | 35 API-Symbole, 33 Ereignisse, 11 CVars und 46 Widget-Methoden im Forever-Dump nachgewiesen. Zusätzliche FrameXML-Prüfungen im Build 71542. Der Abgleich prüft Namen und ausgewählte Quellstellen, keine vollständige Ausführung im Client. |
| Daten | 185 Tooltip-Namen und 73 Dateipfade separat abgeglichen. DB2-Abgleich für alle 73 Kit/Datei-Paare und 163 historische Display-/Modellpaare. Familien, Schritte, bedingte Modelle und Reittier-Stichprobe geprüft. |
| Archiv | TOC, Dateireihenfolge, Bindings-XML, Medienformate und Entpacken geprüft. |

## Beta-Prüfungen

Je 663 Prüfungen für deDE, enUS, zhCN, zhTW, hiIN, esES, esMX, arSA und frFR. hiIN und arSA sind synthetische Eingaben. frFR prüft die englische Rückfallebene. Die Mehrheit der Prüfungen gilt dem vollständigen Sprachbestand und den Bildgrenzen der vorberechneten Texte. Zusätzlich geprüft wurden Entwurf, Abbruch, alle vier Filterpfade, Nachrichten nach Kampfende, Historie, Farbenwechsel, lokale Berichtserstellung, Tod, Beute, GUID-Wechsel, persönliche und wiederverwendete Plaketten, Entfernung und Kameraseite.

Die Lua-Quellen von [RenderTuner 0.8.0](https://www.curseforge.com/wow/addons/rendertuner/files/10397284), [Forever Graphics Enhancer 0.12.0](https://www.curseforge.com/wow/addons/forever-graphics-enhancer/files/10335297) und [Visual Enhancer 3.5.3](https://www.curseforge.com/wow/addons/visual-enhancer/files/9983430) wurden auf relevante Grafikvariablen geprüft. Repräsentative CVar-Änderungen wurden getrennt simuliert. Die Addons wurden nicht gemeinsam in WoW ausgeführt. Die frühere HTML-Vorschau aus Beta 1 wurde bei 390 und 900 Pixeln Breite geprüft.

## Belastung

Pro Sprache blieben 80 Plaketten gleichzeitig im simulierten Bestand. 250 Runden mit je 80 Entfernungen und 80 Wiederzuweisungen ergeben 40.000 Ereignisse. Nach dem Aufwärmen entstanden keine weiteren Plakettenmasken. Ein Referenzlauf mit aktivem Profil und direkter Ereigniszustellung benötigte 0,597 s für deDE und 0,546 s für enUS laut Lua os.clock. Nach Müllsammlung betrug die Änderung des Lua-Heaps jeweils +0,23 KiB. Die Messung enthält den Testaufbau, keine Spielengine, GPU, Texturspeicher oder echte Audioausgabe. Sie erlaubt keine FPS-Prognose.

## Reproduktion aus dem Projektordner

Vorausgesetzt sind Python 3, für Lua-Tests das Paket lupa mit Lua 5.1 und für die optionalen Online-Prüfungen curl. Die Medien sind fertig enthalten. Nur zur Neuerstellung werden Pillow, NumPy und SoundFile benötigt.

```sh
python3 tests/run.py
python3 tests/api.py
python3 tools/data.py --verify
python3 tools/package.py
python3 tests/release.py
```

Der zweite und dritte Befehl benötigen Internet. Der dritte schreibt Data.lua aus den geprüften CSVs erneut. Der vierte baut die ZIP, vergleicht den entpackten Inhalt und führt die Offline-Tests erneut mit diesem Inhalt aus. Der fünfte prüft die Prüfsumme, Dateien, Versionsangaben und lokalen Dokumentationslinks. Die Skripte und Testdoubles liegen im Projekt, außerhalb der vom Spiel geladenen Dateien.

## Abnahme im Spiel

Eine vertraute Person kann die folgenden Prüfungen übernehmen. Für den Einstieg genügt eine harmlose Einheit. Eine betroffene Person sollte sich zum Testen keinen Auslösern aussetzen.

- [ ] In Forever den Build und die geladene Version unter /ash diag vergleichen. Mit Blizzard-UI starten, anschließend mit den tatsächlich verwendeten Plaketten- und Rahmen-Addons wiederholen. Auf Fehler und gesperrte Aktionen achten.
- [ ] Notfalltaste in sicherer Umgebung belegen, mehrmals auslösen und wieder aufheben. Maussperre, Tastatureingaben, kleine Auflösung, große UI-Skalierung und /reload testen.
- [ ] Harmlosen NPC vorübergehend mit „Abdecken“ markieren. Drehen, laufen, zoomen, zwischen nah und fern wechseln. Mehrere Plaketten, Stapelung, Bildschirmrand, Gelände, fehlende Plaketten und Mauszielverlust prüfen. Regel zurücksetzen.
- [ ] Ziel, Fokus und Begleiter rasch wechseln. Im Kampf auf eingeblendete Originalporträts und Schutzlücken achten. Automatische Abdeckung mit anhaltendem Fokus testen.
- [ ] Durch eine unempfindliche Person Familie 3, ein großes Modell und eine untote Sonderform prüfen lassen. Den nativen Schalter gesondert vergleichen, mit deaktivierten lokalen Masken und anschließendem Rücksetzen. Den CVar-Wert allein nicht als Erfolg werten.
- [ ] Original, stumm, sanfte und eigene Klänge prüfen. Schritte, Angriffe, Schaden, Aggro, Tod und Umgebung einzeln vergleichen. Auch Kontrollgegner, andere Sound-Addons und erneute Freigabe nach /ash off testen.
- [ ] Gebietswechsel, Instanz, Tod, Wiederbelebung, Login auf einem anderen Charakter und vollständigen Neustart prüfen. Ereigniszeiten und Speicher im Diagnosebereich bei tatsächlichem Gruppeninhalt protokollieren.


- [ ] Leichenzuordnung vor, während und nach dem Plündern, Plakettenverlust, Leichenzerfall und sofortige Wiederverwendung des Tokens prüfen. Eigenes Ziel und persönliche Plakette gleichzeitig einblenden.
- [ ] Die drei Grafikerweiterungen einzeln bei verschiedenen Sichtweiten, Kameraversatz und Zoom mit manueller und automatischer Reichweite ausprobieren.
- [ ] Alle Designs, UI-Skalierungen, Sprachen und Schriftgrößen prüfen. Besonders arabische Leserichtung, Devanagari-Ligaturen, chinesische Zeichen, Chat und Tastaturbelegung kontrollieren.
