# Codequalität

## Aufbau

| Ordner | Inhalt |
| --- | --- |
| `Sources/Core` | Reine Logik (nur `Foundation`): Modelle, Historie, Auswertungen, Texte, `FocusEngine` (wann zählt Zeit, wann wird gewarnt; die Uhrzeit wird übergeben) |
| `Sources/App` | AppKit-Anbindung: `Controller` (Zustand und Delegates) mit je einer Erweiterung pro Aufgabe |
| `Sources/UI` | SwiftUI-Ansichten, eine Datei pro Bereich, und der Vollbild-Hinweis |
| `Tests/CoreTests` | Tests für `Sources/Core` |

Die App wird von `build.sh` mit `swiftc` als **ein** Modul gebaut, deshalb steht in App und UI kein `import Core`.
`Package.swift` gibt es nur für die Tests. Dateinamen müssen über alle Ordner eindeutig sein.

## Prüfen

```sh
scripts/check.sh            # alles
scripts/refactor-report.sh  # nur die Refactoring-Hinweise
swift test                  # nur die Tests
```

`check.sh` läuft nativ, wenn `swift` installiert ist, sonst (oder mit `CHECK_DOCKER=1`) im Docker-Image `swift:6.1`.
SwiftLint wird in fester Version nach `.build/tools` geladen (oder `SWIFTLINT=/pfad/zu/swiftlint` setzen).

| Schritt | Bedeutung | Bricht ab |
| --- | --- | --- |
| Lint | `.swiftlint.yml` mit `--strict` (Komplexität, Längen, Verschachtelung, Force-Unwrap …) | ja |
| Architektur | `Sources/Core` importiert nur `Foundation` | ja |
| Tests | `swift test` mit Abdeckung von `Sources/Core` | ja |
| Website | JavaScript ist syntaktisch gültig, jeder `data-i`-Schlüssel hat `de`- und `tr`-Text, alle Bilder liegen in `docs/` | ja |
| Refactoring-Hinweise | Niedrigere Schwellen (`scripts/swiftlint-report.yml`) und doppelter Code (`jscpd`) | nein |

`Tests/Screenshots.swift` ist vom Lint ausgenommen.

## CI

`build.yml` führt `check.sh` auf Ubuntu aus. Der macOS-Job testet, prüft die Typen des Screenshot-Werkzeugs
und baut die DMG. Nur dort werden AppKit und SwiftUI übersetzt.

## Klicktest (Tests/UI)

Der CI-Job `ui` baut die App, installiert sie auf einem macOS-Runner und bedient sie wie ein Mensch:
Elemente werden über die Bedienungshilfen gefunden, geklickt und getippt wird mit echten Maus- und
Tastaturereignissen. Geprüft werden Anlegen und Starten, Warnung und Rückkehr, „Kurz raus“ inklusive
Ablauf nach zwei Minuten, „Gedanken parken“, Task beenden, gespeicherte Historie, „Spring-Radar“,
„+10 min“, App freigeben und entziehen, nächster Schritt, Rückkehrkarte (auch nach fünf Minuten
gemeldeter Sperre, deshalb dauert der Job gut zehn Minuten), Einstellungen umschalten und Eintrag löschen. Ergebnis und Screenshot-Kennungen stehen als Annotationen am Lauf
(`ui-results`, `ui-shots`); ein Screenshot wird mit
`gh api repos/<owner>/<repo>/git/blobs/<sha> --jq .content | base64 -d > bild.jpg` geholt.

Der Klicktest ersetzt keinen Test mit echten Menschen: ob sich Pause, Hinweise und Schwellen gut
anfühlen, sagt er nicht.

## Health-Check je Funktion

Stand 29.12.2026. „Klicktest“ = `Tests/UI` auf macOS, „Unit“ = `Tests/CoreTests`, „nur Code“ = gelesen,
nicht ausgeführt.

| Funktion | Geprüft durch | Offen |
|---|---|---|
| Task anlegen und starten | Klicktest, Unit | „Andere App wählen“ (Dateidialog) nur Code |
| Andere Apps ausblenden, „Zurück zur Aufgabe“ | Klicktest, Unit | Vollbild-Apps ungetestet |
| Vollbild-Warnung | Klicktest, Unit | mehrere Monitore nur Code |
| App während des Tasks freigeben / entziehen | Klicktest, Unit | |
| Kurz raus, „Doch dranbleiben“, nächster Schritt | Klicktest, Unit | |
| Rückkehrkarte | Klicktest, Unit | Sperre nur als Systemmeldung nachgestellt, nie echt gesperrt |
| „+10 min“ | Klicktest, Unit | |
| Zähler „zurückgefunden“ | Klicktest, Unit | |
| Gedanken parken (⌃⌥P) | Klicktest, Unit | andere Tastaturbelegungen ungetestet |
| Task beenden, Zeit um, Zusammenfassung | Klicktest | |
| Historie anzeigen und löschen | Klicktest, Unit | |
| Spring-Radar | Klicktest, Unit | Schwellenwert nicht mit Menschen geprüft |
| Einstellungen: Sprache, Autostart, Radar-Schalter | Klicktest | Autostart umschalten nur Code, Türkisch nicht angeklickt |
| Pause bei Schlaf und Sperre | Klicktest (Sperrmeldung), Unit | Schlaf und Benutzerwechsel ungetestet |
