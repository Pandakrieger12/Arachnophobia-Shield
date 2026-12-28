# Bedienung und Grenzen

## Einrichten ohne Begegnung

Das Minimap-Schild öffnet per Linksklick das Menü. Per Ziehen lässt es sich versetzen. Ein Rechtsklick aktiviert den Notfallschutz. Ist die Schaltfläche ausgeblendet, öffnet `/ash` oder `/ashield` das Menü. Das Fenster lässt sich verschieben und per Escape schließen. Die Spielsprache wird automatisch übernommen. Deutsch, Englisch, vereinfachtes Chinesisch, Hindi, Spanisch und Arabisch stehen auch manuell zur Wahl. Sonst gilt Englisch. Schriftgröße, Fensterbreite, Skalierung und fünf Designs einschließlich WoW Forever stehen unter Erscheinungsbild zur Verfügung.

`/ash setup` startet den Assistenten erneut. Sicht und Ton lassen sich unabhängig schalten. Nur Speichern übernimmt den Entwurf. Überspringen verwirft ihn. `/ash news` zeigt die Versionshistorie mit abschaltbarer Startanzeige. `/ash feedback` öffnet kopierbare Links und auf Wunsch einen lokalen Bericht ohne Spielerdaten. Es wird nichts verschickt. Einstellungen gelten accountweit und werden durch WoW bei regulärem Logout oder UI-Neuladen gespeichert.

Für einen Test in ungefährlicher Umgebung eine harmlose Einheit mit sichtbarer Namensplakette anvisieren. Bei Händlern fehlt je nach Spieleinstellung die freundliche Plakette. Ohne sie kann die Regel keine lokale Maske anzeigen. Unter **Erkennung** dessen Regel von Auto auf Abdecken schalten. Anschließend aus unterschiedlichen Entfernungen und Kamerawinkeln prüfen. Dieselbe Regel über Ignorieren wieder auf Auto stellen. Die Vorschau unter Sichtschutz verwendet eine künstliche Plakette ohne Weltmodell.

## Schutzstufen

1. **Lokale Masken** verwenden Tautropfen, Hase oder Rune. Breite 80–420 UI-Einheiten, positiver Höhenversatz nach oben. Der Rahmen folgt der Plakette. Unter **Sichtschutz → Schutzrand je Seite** kommen standardmäßig auf jeder Seite 20 % der Grundbreite dazu. Bei 165 ergeben sich 231 Einheiten Gesamtbreite. Mit Schutzrand bleibt die Größe an die UI-Skalierung gebunden. 0 % stellt die bisherige Plakettenskalierung wieder her. Ein hoher Wert kann benachbarte Gegner oder Anzeigen mit verdecken. Elitegegner und bestimmte Bosse erhalten größere Masken. Die Fläche bleibt für Mausklicks durchlässig. Bei angehäuften oder am Bildschirmrand festgehaltenen Plaketten kann sie neben dem Gegner liegen.
2. **Porträts** verdecken die Blizzard-Porträts von Ziel, Fokus und eigenem Begleiter. Die zusätzliche dauerhafte Option gilt für alle drei, einschließlich harmloser Ziele. Sie reduziert Lücken durch verzögerte Daten beim Wechsel. Der übergeordnete Porträtschalter muss aktiv sein.
3. **Leichen** bleiben bei passender Plakette abgedeckt. Ohne Anker gibt es keine geschätzte Position. Optional schützt eine Vollfläche bei weiterhin beobachteter Leiche mit lesbarer GUID. Ohne Einheit gibt es keine Erkennung. Automatische Reichweite nutzt alle Plaketten, ein manuelles Limit nur bestätigte Distanzen. Niedrige Deckkraft lässt das Modell durchscheinen.
4. **Automatischer Sichtschutz** legt bei mindestens einem Treffer eine undurchsichtige Fläche hinter die normale Benutzeroberfläche. Auch ein Fokus, ein toter Gegner oder ein Begleiter kann den Schutz aktiv halten. Nach dem letzten Treffer verschwindet er wieder. `/ash clear` deaktiviert automatischen Sichtschutz und Leichenvollschutz dauerhaft, bis sie erneut eingeschaltet werden.
5. **Notfallschutz** bedeckt zusätzlich die normale Oberfläche und fängt Mausklicks auf die Fläche ab. Er bleibt bis zur ausdrücklichen Aufhebung aktiv, auch über ein reguläres Neuladen hinweg. Er pausiert das Spiel nicht. Tastatureingaben können weiterhin Aktionen auslösen. Bei ausgeblendeter UI, Ladeschirmen, Filmsequenzen, Fehlern oder anderen darüberliegenden Fenstern besteht keine Abdeckungsgarantie.

Die vier als Spieloption bezeichneten Schalter schreiben nach Klick die betreffenden WoW-CVars. Während des Kampfes überspringt das Addon die Änderung. Diese Werte gelten unabhängig vom Addon und bleiben bei `/ash off` erhalten. Der native Modus ist experimentell. Ein ausgelesenes „An“ bestätigt nur den Schalterwert. Die eigenen Masken bleiben aktiv.

## Erkennung

Die Datenbank umfasst 121 Spinnen einschließlich Sonderformen und Bossen, 23 verwandte Kreaturen und 41 optionale Skorpide. Ergänzend werden die Familien 3 und 20 sowie ausgewählte deutsche und englische Namensbestandteile geprüft. Umbenannte Jägerbegleiter profitieren von der Familienerkennung. Die Spieleridentität wird vom Namensfilter ausgenommen. Namensregeln können irren, zum Beispiel bei mechanischen Kreaturen oder Berufsbezeichnungen.

Eigene NPC-Regeln haben Vorrang. „Ignorieren“ kann deshalb auch eine sonst passende Familie ausschließen. „NPCs mit gesperrter Identität abdecken“ schützt vorsorglich bei nicht lesbaren NPC-Daten. Gerade im Kampf kann das auch harmlose Einheiten erfassen. Vereinzelt fehlen jegliche verwertbaren Daten.

| Befehl | Wirkung |
|---|---|
| `/ash` oder `/ashield` | Menü öffnen oder schließen |
| `/ash on` und `/ash off` | Filter aktivieren oder deaktivieren, angeforderte Dateisperren entsprechend setzen oder lösen |
| `/ash panic` | Unabhängigen Notfallschutz umschalten |
| `/ash clear` | Automatische Vollfläche und Leichenvollschutz ausschalten |
| `/ash diag` | Diagnose aktualisieren und öffnen |
| `/ash add 30` | NPC-ID 30 immer abdecken |
| `/ash ignore 30` | NPC-ID 30 ausnehmen |
| `/ash remove 30` | Eigene Regel für ID 30 entfernen |
| `/ash mount <Zauber-ID>` | Eine eigene Reittier-Aura hinzufügen oder durch erneute Eingabe entfernen |

Für die Reittierliste werden bis zu 32 positive Zauber-IDs akzeptiert. Die Liste ist anfangs leer. Bei aktivierter Option werden registrierte, öffentlich lesbare Auren auf beobachteten Spielern geprüft. Das erfasst weder jedes fremde Reittier noch jede Verwandlung. Eigene Regeln und Auren betreffen Sichtschutz und Hinweistöne. Die Dateisperren richten sich nach den Gruppen.

## Klang

Die Stufen 25, 50 und 100 Prozent beziehen sich auf die Signalamplitude der mitgelieferten Klänge. Eigene OGG nutzen die Effektlautstärke des Spiels. Aus unterdrückt alle Signale.

- **Original** gibt die vom Addon verwalteten Dateien frei.
- **Stummschalten** sperrt die ausgewählten Dateien unabhängig von sichtbaren Gegnern. Die Basisgruppen sind Spinnen und verwandte Kreaturen. Schrittgeräusche sind anfangs an, Flügelatmosphäre und Skorpide aus. Mit allen Gruppen lassen sich 73 Dateisperren anfordern.
- **Sanfte Klänge** ergänzt beim Erscheinen einer Plakette, bei einem erlittenen Treffer und beim Tod kurze eigene Töne. Die Ereignisse sind Näherungen. Eine Plakette kann erneut auftauchen, ein Tod kann ohne lesbares Ereignis bleiben. Der Mindestabstand von 1–10 Sekunden gilt gemeinsam für alle Klänge.
- **Individuell** erlaubt pro Ereignis Aus, Tropfen, Blüte, Ruhe oder Eigene OGG. Das Ändern eines einzelnen Tons wechselt zu Individuell. Bei vollständig beendetem Spiel eigene kurze Ogg-Vorbis-Dateien als `Media/Custom_appear.ogg`, `Media/Custom_hit.ogg` und `Media/Custom_death.ogg` in den Addon-Ordner legen. Auf Großschreibung achten. Danach WoW neu starten und „Hören“ in einem der Klangmodi verwenden. Es gilt der Effektkanal SFX. Vor Updates eigene Dateien sichern.

Die native Stummschaltung wirkt global pro Datei. Schritte, Skorpidtöne und einzelne Kampftöne werden auch anderswo verwendet. Bei störenden Lücken diese Gruppen abschalten. Die Umgebungsoption betrifft den gesamten Klangteppich des betreffenden Naxxramas-Flügels. Andere Addons können dieselben IDs sperren oder wieder freigeben. WoW bietet hier keine getrennte Eigentümerschaft.

## Diagnose und Fehlersuche

„Neu messen“ aktualisiert auch die WoW-Speicherstatistik. Das optionale Zeitprofil misst die eigenen Ereignisbehandlungen in Millisekunden. Treffer zählen Unit-Tokens, deshalb kann beispielsweise ein Ziel mit Plakette zweimal gezählt werden. „Gesperrt“ und „Fehler“ sind laufende Zähler. Die Fehlerzeile zeigt, falls vorhanden, das letzte fehlgeschlagene Ereignis. Ein Strich schließt einzelne abgefangene API-Fehler nicht aus.

Fehlt eine Maske, zuerst Gegnerplaketten, dauerhafte Anzeige, Begleiteroption, Entfernung und Plakettenstapelung prüfen. Nach einem UI-Wechsel mit Blizzard-Standardrahmen vergleichen. Bei deaktivierter UI, fehlender Namensplakette und fehlendem beobachtbaren Token gibt es keine automatische Welterkennung. Questmodelle, Auswahlbildschirme, Gegenstandsicons, Zaubereffekte, Bilder, Texte, Videos und fremde Porträt-Addons sind keine geschützten Flächen. Bei Unsicherheit Notfallschutz aktivieren und eine vertraute Person um Prüfung bitten.
