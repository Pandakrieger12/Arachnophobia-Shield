# Testbericht · 1.0.0 · 21.12.2026

**Stand** — Automatisierte Lua-Tests und statische Datenprüfungen erfolgreich. Kein WoW-Spielclient in der Arbeitsumgebung. Die folgende Abnahme im echten Client bleibt erforderlich.

## Automatisierte Prüfungen

Die Testumgebung lädt die acht Lua-Module in TOC-Reihenfolge mit Lua 5.1 über Lupa 2.9. Sie ersetzt die WoW-Umgebung durch simulierte Frames, Ereignisse, Einheiten, CVars und Audiocalls. Die Testdaten enthalten harmlose Platzhalter für geheime Werte. Sie simulieren keine echte Sicherheitsgrenze.

| Bereich | Ergebnis |
|---|---|
| deDE und enUS | Je 254 gezählte Prüfungen bestanden, darunter alle 185 Datenbankeinträge pro Sprache. Zusätzliche Prüfungen im Python-Runner. |
| Erkennung | ID, Familie, GUID, Namen, fremde Spieler, Begleiter, Reittier-Aura, eigene Ein- und Ausschlüsse, eingeschränkte Werte und fehlerhafte Optionen geprüft. |
| Anzeige | Mehrere Gegner, Plakettenwechsel, verbotene Frames, versteckte Eltern, Bossgröße, Zielwechsel, dauerhafte Porträts, verschwundenes Mausziel, Notfall- und Automatikschutz geprüft. |
| Einstellungen | Alle fünf Register und ihre Schaltflächen aufgerufen, Minimap-Ziehen, Vorschau, Spieloptionen und Kampfsperre geprüft. |
| Audio | 63 Standard- und 73 mögliche Dateisperren, Freigabe, einzelne fehlerhafte Sperre, Original, eigene Datei, Signalabstand, Treffer, öffentliche und gesperrte Todesereignisse geprüft. Kein realer Hörtest. |
| Lebenszyklus | Kampf- und Gebietswechsel sowie neue Lua-Laufzeiten mit übertragenen Einstellungen für Reload, Charakterwechsel und Neustart geprüft. |
| Kompatibilität | 29 API-Symbole, 26 Ereignisse, 4 CVars und 35 Widget-Methoden im Forever-Dump nachgewiesen. Zusätzliche FrameXML-Prüfungen im Build 71542. Der Abgleich prüft Namen und ausgewählte Quellstellen, keine vollständige Ausführung im Client. |
| Daten | 185 Tooltip-Namen und 73 Dateipfade separat abgeglichen. DB2-Abgleich für alle 73 Kit/Datei-Paare und 163 historische Display-/Modellpaare. Familien, Schritte, bedingte Modelle und Reittier-Stichprobe geprüft. |
| Archiv | TOC, Dateireihenfolge, Bindings-XML, Medienformate und Entpacken geprüft. |

## Belastung

Pro Sprache blieben 80 Plaketten gleichzeitig im simulierten Bestand. 250 Runden mit je 80 Entfernungen und 80 Wiederzuweisungen ergeben 40.000 Ereignisse. Nach dem Aufwärmen entstanden keine weiteren Plakettenmasken. Ein Referenzlauf mit aktivem Profil und direkter Ereigniszustellung benötigte 0,541 s für deDE und 0,536 s für enUS laut Lua os.clock. Nach Müllsammlung betrug die Änderung des Lua-Heaps −0,70 beziehungsweise −0,44 KiB. Kleine negative Differenzen entstehen bei der Speicherbereinigung. Die Messung enthält den Testaufbau, keine Spielengine, GPU, Texturspeicher oder echte Audioausgabe. Sie erlaubt keine FPS-Prognose.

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
