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
