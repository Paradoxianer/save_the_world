# Task-Design: Chains, Gatekeeper & Balancing

Dieses Dokument beschreibt, wie Task-Listen für Stages gebaut werden — mit dem
Ziel, dass **Chains kontrollierbar bleiben** und **Gatekeeper-Aufgaben genau
einmal auftauchen**.

## Das Grundproblem (und seine Lösung)

Früher galt: Wenn Task A per `AddTask` einen Gatekeeper einblendet, dann
blendet A ihn bei *jedem* Abschluss wieder ein — auch nachdem der Gatekeeper
längst erledigt ist. Der einzige Ausweg war, Task A nach dem ersten Durchlauf
durch eine Kopie ohne `AddTask` zu ersetzen (siehe das
`Bibellesen` → `Stille Zeit`-Muster in Stage 0). Das skaliert nicht über 34
Stages.

**Die Lösung ist das `once`-Flag am Task:**

```dart
Task(
  name: "Leiter-Mentoring",
  isMilestone: true,   // => once ist automatisch true
  ...
)
```

Verhalten von `once`-Tasks:

1. **Selbstaufräumend:** Nach dem ersten Abschluss entfernt sich der Task
   selbst aus der aktiven Liste. Ein `RemoveTask(task: <sich selbst>)` im
   Modifier ist nicht mehr nötig (schadet aber auch nicht).
2. **Dauerhaft gesperrt:** Der Name wandert in `Game.completedOnceTasks`
   (wird in `Game.json` gespeichert). `AddTask`, Random-Events und
   `initStage` blenden ihn **nie wieder** ein — egal wie viele Chains auf ihn
   zeigen.
3. **Default:** `once` ist automatisch `true` für `isMilestone`-Tasks und
   `false` für alle anderen. Beides kann explizit überschrieben werden
   (`once: true` für einmalige Tutorial-/Story-Tasks, `once: false` für einen
   theoretisch wiederholbaren Meilenstein).

**Konsequenz für den Stage-Bau:** Chain-Starter dürfen ihren `AddTask` auf den
Gatekeeper einfach behalten und beliebig oft wiederholbar sein. Es braucht
keine Ersatz-Kopien mehr.

## Task-Rollen pro Stage

Jede Stage folgt demselben Bauplan (siehe `stage_4.dart` als Referenz):

| Rolle | Zweck | Eigenschaften |
|---|---|---|
| **Basis** | Ressourcen-Loop (Zeit, Glauben, Geld) | Wiederholbar; `baseSleep`, `baseBible`, `collectMoney` aus `common_tasks.dart` |
| **Chain-Starter** | Führt zum Gatekeeper hin | Wiederholbar, `AddTask` auf nächstes Chain-Glied |
| **Gatekeeper** | Hebt das Member-Limit per `SetMax` auf die nächste Level-Schwelle | `isMilestone: true` (⇒ `once`), teuer, genau **einer pro Stage** |
| **Wartung** | Beschäftigung nach dem Gatekeeper | Wird oft vom Gatekeeper per `AddTask` freigeschaltet |
| **Krise** | Random-Event mit `timeToSolve` | In `randomTasks` eintragen; `missed` bestraft und blendet ggf. neu ein |

## Regeln für Chains

1. **Alles bleibt in der Stage:** `Game.getTask()` sucht nur in `allTasks`
   der *aktuellen* Stage. Jeder Name, auf den ein `AddTask`/`RemoveTask`/…
   zeigt, muss in `allTasks` derselben Stage stehen — sonst bricht die Chain
   beim Levelaufstieg oder sofort still ab.
2. **Ein Gatekeeper pro Stage,** und sein `SetMax(Member)` muss exakt die
   nächste Schwelle aus `levels` (globals.dart) setzen.
3. **Jeder Task muss erreichbar sein:** über `activeTasks`, `randomTasks`
   oder als Ziel eines `AddTask`. Alles andere ist toter Content.
4. **Jede Stage braucht Zeit-Regeneration** (`baseSleep`), sonst kann der
   Spieler in eine Sackgasse laufen.

## Das Sicherheitsnetz: `stage_integrity_test.dart`

Alle Regeln oben werden automatisch geprüft:

```bash
flutter test test/unit/stage_integrity_test.dart
```

Der Test läuft über **alle registrierten Stages** und meldet pro Stage:

- nicht auflösbare Chain-Verweise (Regel 1),
- fehlende/mehrfache Gatekeeper und falsche `SetMax`-Werte (Regel 2),
- unerreichbare Tasks (Regel 3),
- fehlendes `Schlafen` (Regel 4),
- doppelte Task-Namen, kaputte `activeTasks`/`randomTasks`-Einträge,
- fehlende Stage-Registrierungen (`allStages` vs. `levels`).

**Workflow beim Bauen einer neuen Stage:** Stage-Datei schreiben → in
`stages.dart` registrieren → Integrity-Test laufen lassen → Fehlerliste
abarbeiten. Erst danach ins Balancing gehen (`architect_balancing_bot_test`).

## Balancing-Daumenregeln

- Der Gatekeeper soll das *Ziel* der Stage sein: seine Kosten so wählen, dass
  der Spieler mehrere Durchläufe der Basis-/Chain-Tasks braucht.
- **Preise folgen dem Einkommen, nicht dem Bauchgefühl.** Das Einkommen wächst
  mit der Mitgliederzahl `M` beim Betreten der Stage. Ab Stage 15 verdient ein
  gemütlicher Spieler je Minute etwa `0,45 M` Glauben, `0,06 M` Weisheit und
  (je nach Ausbau) `10-35 M` Geld und `0,7-2,5 M` Ansehen. Richtwerte:

  | Rolle | Preis in Minuten Einkommen |
  |---|---|
  | Krise | 0,5 je Ressource (0,8, wenn es nur eine ist), Folgekrise x 1,3 |
  | Kettenschritt | 1 je Ressource (1,5, wenn es nur eine ist) |
  | Automatisierung | 5 Geld, 2 Weisheit |
  | Wachstumsaufgabe | ein Viertel des Geldes, das in ihrer Dauer hereinkommt |
  | Meilenstein | mit dem Bot messen: gemütlicher Spieler fertig nach 50-90 % der Stage |

- **Eine wiederkehrende Krise darf sich nicht selbst unbezahlbar machen.** Nimmt
  das Verpassen dieselbe Ressource weg, die das Lösen kostet, muss der Preis
  innerhalb der Frist sicher verdient sein (`<= 0,4 x Frist` Einkommen).
  Sonst ist sie ab dem ersten Verpassen eine Endlosschleife (so geschehen mit
  "Sponsoren-Rückzug" in Stage 19). Jede Strafe braucht eine sichtbare Frist.
- **Wartung lohnt sich.** Sie kostet nie mehr Weisheit, als sie bringt, und ihr
  Ertrag wächst mit der Gemeinde: Eine Zeit Wartung ist etwa so viel wert wie
  eine Zeit Beten (`0,03 M` Glauben oder der Gegenwert).
- **Beten, Bibellesen und das Wirken des Heiligen Geistes** haben einen
  Grundbetrag (`base`) plus einen Anteil der Mitglieder. So zählen sie in der
  Hausgemeinde und bleiben in der Weltkirche unverzichtbar.
- **Gleicher Name, neue Fassung:** Beim Stage-Wechsel ersetzt die Fassung der
  neuen Stage die alte. Eine laufende Aufgabe macht an gleicher Stelle weiter.
- `duration`/`timeToSolve` skalieren mit der Stage-Größe (vgl. Stage 30:
  Minuten statt Sekunden).
- **Eine Wachstumsaufgabe pro Stage (ab Stage 8).** Ihr Ertrag ist ein Anteil
  der aktuellen Mitglieder (`multiplierResourceName: "Member"`), sie bleibt
  dadurch bei jeder Größe spürbar. Der Vorgänger gehört in `handedOverTasks`
  der neuen Stage, sonst addieren sich die Prozente. Anhaltspunkt für 30 s
  Dauer und Zielzeit `T` (Minuten):
  `Anteil ≈ (ln(Ziel/Start) / T − 0,003) × 0,6`, danach mit dem Bot messen.
- **Wiederkehrende Krisen nicht mit der Ressource bezahlen, auf die der
  Meilenstein spart** - sonst frisst das Lösen den Fortschritt auf (so
  geschehen in Stage 11, 12 und 16).
- **Alte Aufgaben gehen in den Ruhestand.** Wechselt die Größenordnung, nennt
  die Stage in `retiresTasksBefore` die älteste Stage, deren Aufgaben noch
  bleiben (= der vorige Wechsel), und erklärt in `retirementMessage`, wer die
  Arbeit jetzt übernimmt. Es bleiben immer: die Kernaufgaben
  (`coreTaskNames`), noch nicht gebaute Generatoren
  (`Task.isUnusedGenerator`) und laufende Automatisierungen.
  **Folge für neue Aufgaben:** Wer später eine Ressource braucht, darf sich
  nicht auf eine Aufgabe verlassen, die mehr als einen Wechsel zurückliegt.
- **Versuchungen** (schnelles Wachstum mit Folgen): Zulauf sofort, die gesunde
  Wachstumsaufgabe per `DisableTaskModifier` sperren und eine Folgekrise
  einblenden, die sie beim Lösen *und* beim Verpassen wieder freigibt.
