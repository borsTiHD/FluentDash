# Verbesserungen mit Rainmeter 5

Stand: 29.12.2026, Rainmeter 5.0.3, Ausgangspunkt Commit `e2e8c6e`.
Quellen: [Changelog 5.0](https://www.rainmeter.net/changes-5.0/), [Scale and Zoom](https://docs.rainmeter.net/manual/scale-and-zoom/), [Versionsverlauf](https://docs.rainmeter.net/history/).

Status: Vorschlag, noch nichts umgesetzt. Was nicht in der Doku steht und erst ausprobiert werden muss, ist mit **Prüfen** markiert.

## Übersicht

| Etappe | Inhalt | Nutzen |
|---|---|---|
| 1 | Dateien auf UTF-8 umstellen | Sonderregel für Windows-1252 entfällt, die folgenden Etappen werden sicherer |
| 2 | Eingebauter Zoom statt `SkinZoom` und `DetailsZoom` | Viel weniger Code, Größe mit der Maus änderbar |
| 3 | LibreMeter-Plugin entfernen | Kein Einfrieren mehr möglich, voraussichtlich kein .NET mehr in Rainmeter |
| 4 | Wiederholungen mit `@Inherit` kürzen | Leichter zu pflegen |
| 5 | MUSICdash und NOTESdash modernisieren (optional) | Weniger Plugins, nur sinnvoll, wenn die Skins wieder benutzt werden |

Jede Etappe ist für sich lauffähig und bekommt eigene Commits.

## Arbeitsweise

- Entwickelt wird in `D:\Development\Workspace\FluentDash` auf einem eigenen Branch, z. B. `feat/rainmeter-5`.
- Rainmeter lädt die Skins weiterhin aus `D:\OneDrive\Dokumente\Rainmeter\Skins\FluentDash`. Änderungen sind erst zu sehen, wenn sie dort ankommen. Vorschlag: dort den Branch direkt aus dem lokalen Klon holen (`git pull D:/Development/Workspace/FluentDash feat/rainmeter-5`), ein Push zu GitHub ist dafür nicht nötig.
- Die Skins schreiben selbst in ihren Ordner (`Variables.inc`, `Notes.txt`, `URL.txt`). Vor jedem Holen dort `git status` prüfen.
- Danach die Skins aktualisieren und im Debug-Dialog (Strg+Klick auf das Tray-Symbol) das Log ansehen. Der Reiter „Skins“ kann einen Skin beim Speichern automatisch neu laden.
- Vor Etappe 2 Screenshots aller Skins und Detailfenster als Vergleich machen.
- `AGENTS.md` und `readme.md` in derselben Etappe anpassen, in der sich das Verhalten ändert.

## Etappe 1: UTF-8

Rainmeter 5 unterstützt UTF-8 vollständig und behält die Kodierung auch bei `!WriteKeyValue` bei.

**Schritte**

1. Zuerst nur `RAMdash\RAMdash.ini` von Windows-1252 nach UTF-8 umwandeln und testen.
2. Dann `Variables.inc`, `CPUdash\CPUdash-8core.ini`, `GPUdash\GPUdash.ini`, `WEATHERdash\WEATHERdash.ini` und `iCUEdash\iCUEWatercooler.ini`.
3. Zeilenenden (CRLF) beibehalten, sonst nichts ändern.
4. Die Lua-Skripte bleiben, wie sie sind: Sie sind reines ASCII und schreiben das Gradzeichen als `\176`.
5. `@Resources\Notes.txt` nicht anfassen, die Datei schreibt NOTESdash selbst.
6. Abschnitt „File encoding“ in `AGENTS.md` ersetzen.

**Prüfen**

- [ ] `°`, `ä`, `ö`, `ü` erscheinen richtig. Falls nicht: UTF-8 mit BOM versuchen.
- [ ] Mausrad über einem Detailfenster speichert `DetailsZoom`, und `Variables.inc` ist danach noch UTF-8.
- [ ] `git diff` zeigt keine `�` mehr.

## Etappe 2: Eingebauter Zoom

Heute gibt es zwei selbst gebaute Lösungen: `SkinZoom` (346 Multiplikationen plus `styleZoom`) und `DetailsZoom` (`TransformationMatrix` in jedem Meter). Rainmeter 5 vergrößert Skins selbst und zeichnet sie dabei neu in der Zielgröße.

> Bis zum Umbau den Zoom von Rainmeter bei diesen Skins auf 100 % lassen. Er käme zu `SkinZoom=1.25` dazu, und die Detailfenster würden falsch platziert.

### 2a: RAMdash als Probe

1. In `RAMdash.ini` `(Round(20 * #SkinZoom#))` durch `20` ersetzen usw., `MeterStyle=styleZoom` und `@IncludeZoom` entfernen.
2. Der Info-Knopf übergibt `[$SkinZoomedW]` statt `#CURRENTCONFIGWIDTH#`, denn `#CURRENTCONFIGWIDTH#` ist die Breite ohne Zoom.
3. Zoom setzen: `[!SetZoomFactor 1.25 "FluentDash\RAMdash"]`. Rainmeter speichert ihn in `Rainmeter.ini`.

**Prüfen**, bevor es weitergeht

- [ ] Größe und Position wie vorher, Schrift und Graph mindestens so scharf.
- [ ] Info-Knopf und Tooltip reagieren genau dort, wo sie gezeichnet sind, auch bei 80 % und 150 %.
- [ ] Das Detailfenster öffnet sich direkt neben dem Skin.
- [ ] FrostedGlass (Hintergrund, runde Ecken) füllt den Skin weiterhin aus.

### 2b: Detailfenster

`Details.inc` und `Details.lua` gelten für alle sechs Fenster, deshalb werden sie zusammen umgestellt.

1. Zuerst **prüfen**:
   - [ ] Behält ein Fenster bei `!SetZoomFactor` Graphen und Höchstwerte? Wenn nicht, bleibt es hier bei der heutigen Lösung.
   - [ ] Liefert `$MouseX$` bei 150 % Werte mit oder ohne Zoom? Das steht nicht in der Doku und entscheidet über `D.click()`.
2. `Details.inc`: `TransformationMatrix` und die Gruppe `Zoom` aus den Styles entfernen, `Background` ohne `#DetailsZoom#`.
3. Eigene `TransformationMatrix`-Zeilen in `COOLINGdetails.ini` und `SSDdetails.ini` entfernen, ebenso Gruppenzuordnungen zu `Zoom`.
4. `Details.lua`:
   - Zoom aus `[$SkinZoomFactor]` lesen, damit auch eine mit der Maus geänderte Größe stimmt.
   - `applyZoom()` durch `!SetZoomFactor` ersetzen. Das Mausrad setzt ihn für alle Fenster: `[!Skin:SetZoomFactor "Group=FluentDetails" …]`.
   - `resize()` nur noch für wechselnde Höhen (`D.setHeight`), `D.click()` je nach Ergebnis aus Schritt 1 vereinfachen.
   - `place()` und `limit()` rechnen weiter mit Breite × Zoom.
5. `DetailsZoom` aus `Variables.inc` entfernen und die Fenster einmalig auf 150 % stellen.

**Prüfen**

- [ ] Öffnen, Schließen, Anpinnen und Verschieben wie bisher.
- [ ] Mausrad ändert alle Fenster, und die Größe bleibt nach einem Neustart.
- [ ] Das Fenster ragt nie aus dem Bildschirm und wechselt am Rand auf die linke Seite.

### 2c: Übrige Skins

1. `CPUdash-8core.ini`, `GPUdash.ini`, `NETdash.ini`, `COOLINGdash.ini` und `SSDdash\Drives.inc` samt der drei `SSDdash*.ini` wie RAMdash umstellen, einen Skin pro Commit. Den Zoom jeweils sofort auf 125 % setzen.
2. In `Cooling.lua` und `Drives.lua` die Variable `zoom` entfernen.
3. Prüfen, ob Tooltip und Mausaktion von `Drive<n>Area` und `Fan<n>Area` auf die sichtbaren Meter können. Wo eine Fläche mehrere Meter abdeckt, bleibt sie.
4. Zum Schluss `@Resources\Zoom.inc` und `SkinZoom` löschen. `AGENTS.md` („Size of the skins“, „Details windows“) und `readme.md` („Size“) anpassen.

**Prüfen**

- [ ] Suche nach `SkinZoom`, `styleZoom` und `DetailsZoom` im Repo ist leer (außer in diesem Plan).
- [ ] Vergleich mit den Screenshots, Tooltips aller Laufwerke und Lüfter, Klick auf ein Laufwerk.

## Etappe 3: LibreMeter entfernen

CPUdash, GPUdash und RAMdash fragen 36 Sensoren (20 + 14 + 2) einzeln und blockierend ab. SSDdash, COOLINGdash und die Detailfenster lesen dieselben Werte längst aus einem einzigen, nicht blockierenden Abruf von `data.json`.

**Schritte**

1. Neues Skript, z. B. `@Resources\Sensors\LibreHardwareMonitor\Sensors.lua`: liest `data.json`, sucht die IDs aus `Variables.inc` und schreibt die Werte in die Messungen (`!SetOption … Formula`, wie in `NETdash.lua`).
2. In `CPU.inc`, `GPU.inc` und `RAM.inc` wird aus jeder LibreMeter-Messung ein `Measure=Calc` mit gleichem Namen und `SensorId`. Bereiche, `IfCondition`s und Meter in den Skins bleiben unverändert, die HWiNFO-Dateien auch.
3. `Guard.inc` durch eine einfachere Datei mit `Process` und `WebParser` ersetzen, `Guard.lua` löschen. Der Prozess-Check bleibt, damit kein Abruf ins Leere läuft.
4. Abruf bei jedem Update statt alle `LHM-CheckRate` Updates, sonst werden die Werte träger als heute. RAMdash kann beim langsamen Takt bleiben.
5. Fehlt eine ID, bleibt der Wert 0 und das Log nennt sie einmal, wie bisher.
6. `AGENTS.md` („LibreHardwareMonitor specifics“) und `readme.md` („Sensors“) anpassen.

`JsonPointer` aus Rainmeter 5 passt hier nicht: Es findet Werte über ihre Position in der Liste, und die kann sich mit neuer Hardware verschieben. Die `SensorId` ist verlässlicher.

**Prüfen**

- [ ] Alle Werte stimmen mit LibreHardwareMonitor überein, Farben wechseln an den Grenzwerten.
- [ ] LibreHardwareMonitor beenden und wieder starten: Rainmeter bleibt bedienbar, die Werte kommen von selbst zurück.
- [ ] Eine absichtlich falsche ID blockiert nichts und erscheint einmal im Log.
- [ ] `SensorSource=HWiNFO` funktioniert noch.
- [ ] Nach einem Neustart hat `Rainmeter.exe` weder `LibreMeter.dll` noch `clr.dll` geladen.
- [ ] CPU-Last nicht höher als vorher (gemessen: rund 62 ms Rechenzeit pro Sekunde, 155 MB RAM).

**Möglicher Zusatz:** Skin und Detailfenster von CPU und GPU laden `data.json` danach beide bei jedem Update (je rund 98 KB, wenige Millisekunden). Nur falls die Messung das nahelegt, schickt der Skin die Werte wie bei COOLINGdash an sein Fenster.

## Etappe 4: `@Inherit`

`@Inherit` funktioniert wie `MeterStyle`, aber auch für Messungen.

1. Gemeinsame Optionen der Laufwerksmessungen in `SSDdash\Drives.inc` und `SSDdash\Details\SSDdetails.ini` (4262 Zeilen) in eigene Abschnitte ziehen.
2. Danach `COOLINGdetails.ini` und die Kern-Messungen in `CPUdash-8core.ini` ansehen.

Zu beachten:

- `Measure`, `Meter` und `@Inherit` selbst werden nicht vererbt, es gibt nur eine Ebene.
- Setzt ein Meter `@Inherit`, gilt sein `MeterStyle` nicht mehr. Beides nicht mischen.
- **Prüfen:** `Drives.lua` setzt Optionen per `!SetOption`, das muss Vorrang vor geerbten Werten haben.

Das ändert nichts an Aussehen oder Tempo. Nach Etappe 2 neu entscheiden, ob es sich noch lohnt.

## Etappe 5 (optional): Unbenutzte Skins

- **MUSICdash:** `NowPlaying` mit `PlayerName=Windows` liest Spotify und unterstützte Browser direkt aus Windows. Das könnte WebNowPlaying samt Browser-Add-on und die doppelten Dateien für Chrome und Firefox ersetzen. **Prüfen**, ob Cover, Lautstärke und Zufallswiedergabe weiter gehen. Welche Funktionen es gibt, hängt vom Player ab.
- **NOTESdash:** Das `TextEdit`-Meter ersetzt das veraltete `InputText`, die Notiz wird direkt im Skin bearbeitet.

## Bewusst nicht geplant

- **`Update=… | Invisible …`:** Verdeckte Skins würden seltener messen. Graphen, Höchstwerte und die Daten für die Detailfenster hätten Lücken. Das Zeichnen verdeckter Skins spart Rainmeter 5 ohnehin von selbst.
- **FRITZ!Box über WebParser:** Der Changelog nennt keine POST-Anfragen, `curl` bleibt nötig.
- **SVG-Symbole:** Nur WEATHERdash hätte etwas davon, und der wird nicht benutzt.
- **`SyntaxVersion=2`:** Bringt den Skins nichts Neues, weil `AccurateText=1` schon gesetzt ist. Außerdem müsste `%SystemRoot%` in `NETdash.ini` umgeschrieben werden.
