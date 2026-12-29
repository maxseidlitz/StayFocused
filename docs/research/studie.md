# Studie: Was stoppt das Hin- und Herspringen am Mac?

Stand: 29.12.2026. Ziel: die wenigen Features finden, die Menschen mit ADHS (oder mit viel Tab-Hopping)
helfen, bei einer Sache zu bleiben, **ohne** sie einzusperren. Multitasking bleibt möglich, wenn es sein muss.

## Methode und ihre Grenzen

| Quelle | Umfang | Verlässlichkeit |
|---|---|---|
| Websuche (Blogs, App-Store, Studien) | ca. 10 Suchen | Blogs sind meist Herstellerwerbung |
| Öffentliche GitHub-Issues von Fokus-/Blocker-Tools | 138 Treffer, davon **nur 33 einschlägig**, überwiegend SelfControl | kleine, technisch geprägte Stichprobe |
| Forschungsliteratur | 4 Arbeiten | nicht alle im Volltext geprüft |
| **Reddit** | **nicht ausgewertet** | In der Arbeitsumgebung gesperrt, der Suchdienst darf reddit.com nicht lesen |

Die Klassifikation der Issues lief mit einem kleinen Sprachmodell (Haiku) und wurde nicht von Hand
nachkodiert. Die Zahlen zeigen Richtungen, keine Häufigkeiten in der Bevölkerung.

## Was Nutzer beklagen (GitHub-Issues, n = 33)

| Kategorie | Anzahl | Typisches Beispiel |
|---|---|---|
| Zu starr (Ausnahmen, Pausen fehlen) | 8 | „Emergency Undo“, Unterseiten statt ganzer Website erlauben |
| Zu leicht zu umgehen | 5 | Uhrzeit ändern, hosts-Datei bearbeiten |
| Vergisst zu starten / will Zeitpläne | 5 | Pomodoro-Modus, automatische Blöcke |
| App-Wechsel / Überblick | 2 | Timer in der Menüleiste sichtbar halten |
| Statistik | 2 | |
| Sonstige Fehler und Wünsche | 11 | |

## Was die Forschung sagt

- **Aufmerksamkeitsrest:** Wer eine Aufgabe unfertig verlässt, hängt gedanklich daran fest (Leroy 2009).
  Ein kurzer „Ready-to-resume“-Plan vor dem Wechsel verringert das (Leroy & Glomb 2018,
  *Organization Science* 29(3)). Getestet wurde die Leistung in der Zwischenaufgabe, nicht die Rückkehr.
- **Kurze Reibung:** Ein kurzer Stopp mit Bedenkzeit und Abbruch-Option senkt das Öffnen ablenkender Apps
  (Grüning et al. 2023, *PNAS* 120, „one sec“, Smartphone, nicht ADHS-spezifisch).
- **Wenn-dann-Pläne:** Kinder mit ADHS hemmten Reaktionen damit so gut wie Kinder ohne ADHS
  (Gawrilow & Gollwitzer 2008, Laboraufgabe). Übertragung auf Erwachsene am Rechner ist eine Annahme.
- **Starre Blocker passen schlecht:** Neurodivergente Studierende beschrieben, dass starre Vorgaben mit
  ihrem Arbeitsrhythmus kollidieren (ACM CHI 2026, nur über Suchzusammenfassungen gelesen; ob sie die
  Werkzeuge deshalb aufgeben, ist damit nicht belegt).

## Entscheidung: drei Features

| Feature | Problem | Beleg | Stärke |
|---|---|---|---|
| **Kurz raus** | „Ich muss nur kurz …“ endet in 30 Minuten | Reibung (Grüning), Wiedereinstiegsplan (Leroy & Glomb), „zu starr“ (8 Issues) | gut |
| **Gedanken parken** | Ein Einfall reißt einen raus | Aufmerksamkeitsrest, verbreitete „Parking lot“-Praxis. **Kein Beleg in den Issues** | mittel |
| **Spring-Radar** | Man springt herum und vergisst, einen Task zu starten | „vergisst zu starten“ (5 Issues), Auftrag des Projekts | mittel, Schwellenwerte sind Annahmen |

### Kurz raus
Im Warnbild gibt es neben „Zurück zur Aufgabe“ den Knopf „Kurz raus“. Er wird erst nach 5 Sekunden Atempause
aktiv. Man notiert optional den nächsten Schritt, dann ist 2 Minuten Ruhe (Countdown in der Menüleiste).
Danach kommt das Warnbild zurück und zeigt den notierten Schritt.

### Gedanken parken
Tastenkürzel ⌃⌥P öffnet ein kleines Feld. Eintippen, Enter, weiterarbeiten. Die Liste erscheint am
Ende des Tasks und in der Historie.

### Spring-Radar
Läuft kein Task und wechselst du innerhalb von 2 Minuten 8-mal die App, meldet sich StayFocused sanft
(kein Vollbild): „Du springst gerade. Eine Sache wählen?“ Höchstens alle 30 Minuten, abschaltbar.

## Nachtrag (Runde 3)

Zwei Sprachmodell-Agenten haben erneut gesucht (Foren, App-Bewertungen, Studien; **wieder ohne Reddit**).
Ihre Zitate stammen aus Suchzusammenfassungen und sind nicht an den Originalseiten geprüft, deshalb stehen
sie hier nicht.

**Neu belastbar:** [arXiv 2610.12629](https://arxiv.org/abs/2610.12629) wertet 5.379 Beiträge aus r/ADHD aus
(Sekundäranalyse anderer, keine eigene Reddit-Recherche; Preprint; an den zitierten Stellen im Volltext geprüft).

- Schuld und Selbstvorwürfe: 55,1 % der Beiträge. Ausweichen statt anfangen: 68,9 %.
- Manche Mitglieder werten es als Erfolg, Ablenkung früher zu bemerken und zurückzukommen. Die Autoren
  schlagen vor, die Rückkehr als Fortschritt zu zeigen und einen machbaren nächsten Schritt anzubieten,
  und schreiben selbst, dass die Wirkung **nicht belegt** ist.
- Grenzen: Es geht um digitales Leben allgemein, nicht um App-Wechsel am Mac. Unterbrechungen innerhalb
  einer Aufgabe waren das seltenste Thema (3,4 %), die Rückkehrkarte ist also schwach belegt.

| Änderung | Warum |
|---|---|
| Nächster Schritt bleibt sichtbar, Karte nach 5+ Minuten Sperre | „machbarer nächster Schritt“; vorher sah man die Notiz nur im Warnbild |
| „+10 min“ bei „Zeit um“ | Das harte Ende unterbricht, wenn man gerade drin ist (nur Einzelstimmen) |
| „2× zurückgefunden“ statt „2× abgelenkt“ | Rückkehr als Fortschritt, weniger Selbstvorwurf |

Zurückgestellt: Erkennen eines einzelnen langen Abschweifens (Fehlalarme), Ablenkung innerhalb erlaubter
Apps (braucht weitere Berechtigungen), längere Pause bei wiederholtem „Kurz raus“ (nicht belegt).

Bekannte Grenze: Wer weggeht, ohne zu sperren, sammelt weiter Fokuszeit, solange eine erlaubte App vorne ist.

## Bewusst nicht gebaut

- **Websites/Tabs blockieren:** braucht Bedienungshilfen- oder Netzwerkrechte und bricht das Datenschutzversprechen.
- **Unumgehbare Sperre:** widerspricht dem Befund zu starren Blockern und der Idee „wenn es sein muss“.
- **KI-Erkennung von Ablenkung:** braucht Bildschirminhalte oder Netzwerk.

## Offene Fragen für echte Nutzertests

1. Sind 5 s Pause und 2 min Auszeit richtig, oder nervt es?
2. Ist 8 Wechsel in 2 Minuten eine brauchbare Schwelle? (Entwickler wechseln oft legitim.)
3. Reddit-Auswertung nachholen, sobald der Zugriff möglich ist.

## Quellen

- https://econpapers.repec.org/RePEc:inm:ororsc:v:29:y:2018:i:3:p:380-397
- https://pmc.ncbi.nlm.nih.gov/articles/PMC9974409
- https://www.socmot.uni-konstanz.de/publications/implementation-intentions-facilitate-response-inhibition-adhd-children
- https://dl.acm.org/doi/10.1145/3772318.3790801
- https://arxiv.org/abs/2610.12629
- https://github.com/SelfControlApp/selfcontrol/issues
