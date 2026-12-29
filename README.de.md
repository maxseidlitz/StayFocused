<p align="center">
  <img src="docs/banner.de.png" alt="StayFocused" width="100%">
</p>

<p align="center"><a href="README.md">English</a> · <b>Deutsch</b> · <a href="README.tr.md">Türkçe</a></p>

<p align="center"><a href="https://maxseidlitz.github.io/StayFocused/?lang=de"><b>🌐 Website</b></a></p>

<p align="center">
  <a href="https://github.com/maxseidlitz/StayFocused/releases/latest/download/StayFocused.dmg"><img alt="Für Mac herunterladen" src="https://img.shields.io/badge/%E2%AC%87%EF%B8%8F_Download_f%C3%BCr_Mac-StayFocused.dmg-2EA44F?style=for-the-badge" height="48"></a>
</p>

<p align="center">
  <img alt="macOS 26+" src="https://img.shields.io/badge/macOS-26%2B-000000?logo=apple&logoColor=white">
  <img alt="Swift" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white">
  <a href="LICENSE"><img alt="MIT" src="https://img.shields.io/badge/License-MIT-blue"></a>
</p>

Eine kleine Menüleisten-App für macOS gegen das Springen von A nach B nach C. Du legst einen Task, eine Dauer und die erlaubten Apps fest. Wechselst du woandershin, sagt dir der ganze Bildschirm: **Geh zurück!**

Sie sperrt nichts. Kurz etwas nachsehen geht weiterhin, du merkst es nur.

## Installieren

Du brauchst einen Mac mit **macOS 26 (Tahoe) oder neuer** ( Menü → Über diesen Mac). Nicht für Windows oder ältere macOS-Versionen.

1. **[StayFocused.dmg herunterladen](https://github.com/maxseidlitz/StayFocused/releases/latest/download/StayFocused.dmg)** und öffnen.
2. **StayFocused** auf **Programme** (Applications) ziehen.
3. StayFocused aus Programme öffnen. macOS meldet, dass es die App nicht überprüfen kann: **Fertig** klicken (nicht „In den Papierkorb“).
4. **Systemeinstellungen → Datenschutz & Sicherheit** öffnen, nach unten scrollen, **Dennoch öffnen** klicken und bestätigen.

Fertig. Oben rechts in der Menüleiste sitzt jetzt die Zielscheibe ◎.

Die App nutzt die Sprache deines Macs. Ändern kannst du sie in den Einstellungen (⚙).

> **Warum Schritt 3 und 4?** Die App ist nicht von Apple notarisiert (dafür braucht man ein kostenpflichtiges Entwicklerkonto), deshalb fragt macOS einmal nach. Mach das nur mit einer DMG von dieser Seite.

## Funktionen

- ☕ **Kurz raus:** 5 Sekunden durchatmen, nächsten Schritt notieren, dann bewusst 2 Minuten frei
- 👋 **Dein Weg zurück:** der nächste Schritt steht im Panel; nach 5+ Minuten Sperre zeigt eine kleine Karte, wo du warst
- ➕ **+10 Minuten**, wenn die Zeit um ist: gleicher Task, gleicher Eintrag in der Historie
- 🅿️ **Gedanken parken:** `⌃⌥P` speichert den Einfall, die Liste kommt am Ende des Tasks
- 🐇 **Spring-Radar:** sanfter Hinweis, wenn du ohne Task viel zwischen Apps springst (abschaltbar)
- 🎯 Task und Restzeit in der Menüleiste, kein Dock-Symbol
- 🪟 Beim Start und bei „Zurück zur Aufgabe“ werden alle nicht erlaubten Apps ausgeblendet
- 🚨 Vollbild-Hinweis auf allen Bildschirmen, Klicks neben der Karte gehen durch
- ➕ Weitere Apps gibst du nur ausdrücklich frei
- 📊 Historie: Zeit pro App, getrennt nach Fokus und Ablenkung, plus wie oft du zurückgefunden hast
- 😴 Pause bei Ruhezustand und gesperrtem Bildschirm
- 🌍 Englisch, Deutsch, Türkisch: folgt der Sprache des Macs
- 🚀 Startet mit dem Mac (in den Einstellungen abschaltbar)

## Screenshots

| Task anlegen | Läuft |
| :---: | :---: |
| <img src="docs/screenshots/de/auswahl.png" width="340" alt="Task anlegen"> | <img src="docs/screenshots/de/laufend.png" width="340" alt="Läuft"> |

| Kurz raus | Spring-Radar |
| :---: | :---: |
| <img src="docs/screenshots/de/pause.png" width="420" alt="Kurz raus"> | <img src="docs/screenshots/de/radar.png" width="300" alt="Spring-Radar"> |

<img src="docs/screenshots/de/warnung.png" alt="Vollbild-Hinweis" width="100%">
<p align="center"><img src="docs/screenshots/de/historie.png" width="520" alt="Historie"></p>

<sub>Screenshots mit Beispieldaten.</sub>

## Datenschutz und Sicherheit

- Kein Netzwerkzugriff, kein Konto, kein Tracking
- Keine Bedienungshilfen- oder Bildschirmaufnahme-Berechtigung
- Die Historie bleibt auf deinem Mac: `~/Library/Application Support/StayFocused/history.json`
- Die DMG baut [GitHub Actions](.github/workflows/build.yml) aus genau diesem Quellcode

Freiwillige Prüfung: Vergleiche die Ausgabe des ersten Befehls mit `StayFocused.dmg.sha256` auf der [Release-Seite](https://github.com/maxseidlitz/StayFocused/releases/latest), oder prüfe mit dem zweiten, wo die Datei gebaut wurde (braucht die GitHub CLI).

```bash
shasum -a 256 ~/Downloads/StayFocused.dmg
```

```bash
gh attestation verify ~/Downloads/StayFocused.dmg -R maxseidlitz/StayFocused
```

## Aktualisieren und entfernen

**Update:** App beenden (⏻ im Panel), neue DMG laden, App in Programme ersetzen. macOS fragt erneut nach „Dennoch öffnen“.

**Entfernen:** in den Einstellungen „Beim Mac-Start öffnen“ ausschalten, beenden, App in den Papierkorb. Für die Historie zusätzlich `~/Library/Application Support/StayFocused` löschen.

## Selbst bauen

Braucht die Xcode Command Line Tools (`xcode-select --install`). `./build.sh` installiert nach Programme, `./build.sh dmg` erzeugt die DMG. Neue Version: `VERSION` in `build.sh` erhöhen und nach `main` mergen. Erlaubt werden ganze Apps, nicht einzelne Fenster oder Websites.

```bash
git clone https://github.com/maxseidlitz/StayFocused.git
```

```bash
cd StayFocused && ./build.sh
```
