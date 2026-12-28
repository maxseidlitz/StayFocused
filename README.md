<p align="center">
  <img src="docs/banner.png" alt="StayFocused – Ein Task. Deine Apps. Sonst nichts." width="100%">
</p>

<p align="center">
  <img alt="Swift" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white">
  <img alt="macOS 26+" src="https://img.shields.io/badge/macOS-26%2B-000000?logo=apple&logoColor=white">
  <img alt="SwiftUI" src="https://img.shields.io/badge/SwiftUI-%2B%20AppKit-0A84FF?logo=swift&logoColor=white">
  <img alt="Liquid Glass" src="https://img.shields.io/badge/Design-Liquid%20Glass-7B61FF">
  <img alt="Abhängigkeiten: keine" src="https://img.shields.io/badge/Abh%C3%A4ngigkeiten-keine-2EA44F">
  <br>
  <img alt="Top-Sprache" src="https://img.shields.io/github/languages/top/maxseidlitz/StayFocused">
  <img alt="Code-Größe" src="https://img.shields.io/github/languages/code-size/maxseidlitz/StayFocused">
  <img alt="Letzter Commit" src="https://img.shields.io/github/last-commit/maxseidlitz/StayFocused">
  <a href="LICENSE"><img alt="Lizenz: MIT" src="https://img.shields.io/badge/Lizenz-MIT-blue"></a>
</p>

Eine kleine Menüleisten-App für macOS gegen das Springen von A nach B nach C. Du legst einen Task, eine Dauer und die erlaubten Apps fest. Wechselst du woandershin, sagt dir der ganze Bildschirm: **Geh zurück!**

Sie sperrt nichts. Kurz etwas nachsehen geht weiterhin, du merkst es nur.

## Screenshots

| Task anlegen | Läuft |
| :---: | :---: |
| <img src="docs/auswahl.png" width="340" alt="Task, Dauer und erlaubte Apps wählen"> | <img src="docs/laufend.png" width="340" alt="Laufender Task mit Zeitring"> |

### Der Hinweis
<img src="docs/warnung.png" alt="Vollbild-Hinweis: Geh zurück!" width="100%">

### Historie
<p align="center"><img src="docs/historie.png" width="520" alt="Historie mit Fokus- und Ablenkungszeit"></p>

<sub>Screenshots mit Beispieldaten. Der Hintergrund hinter dem Hinweis ist ein Platzhalter.</sub>

## Funktionen

- 🎯 Task und Restzeit stehen in der Menüleiste, kein Dock-Symbol
- 🪟 Beim Start werden alle nicht erlaubten Apps ausgeblendet
- 🚨 Vollbild-Hinweis auf allen Bildschirmen, Klicks neben der Karte gehen durch
- ➕ Weitere Apps gibst du nur ausdrücklich im Panel frei
- 📊 Historie: Zeit pro App, getrennt nach Fokus und Ablenkung
- 😴 Pause bei Ruhezustand und gesperrtem Bildschirm
- 🚀 Startet auf Wunsch mit dem Mac

## Installation

Voraussetzungen: macOS 26 oder neuer und die Xcode Command Line Tools (`xcode-select --install`).

```bash
git clone https://github.com/maxseidlitz/StayFocused.git
cd StayFocused
./build.sh
open /Applications/StayFocused.app
```

Beim ersten Start trägt sich die App als Anmeldeobjekt ein. Abschalten kannst du das unten im Panel.

## Datenschutz

Kein Netzwerkzugriff, keine Bedienungshilfen- oder Bildschirmaufnahme-Berechtigung. Die Historie liegt lokal in `~/Library/Application Support/StayFocused/history.json`.

## Grenzen

Erlaubt werden ganze Apps, nicht einzelne Fenster oder Websites.

## Entwicklung

| Datei | Inhalt |
| --- | --- |
| `App.swift` | Menüleiste, Sitzung, App-Wechsel |
| `Views.swift` | Panel und Historie |
| `Overlay.swift` | Vollbild-Hinweis |
| `Core.swift` | Datenmodell und Speicherung |
| `Icon.swift` | erzeugt das App-Icon |

```bash
swiftc Core.swift Tests/main.swift -o /tmp/stayfocused-test && /tmp/stayfocused-test
```
