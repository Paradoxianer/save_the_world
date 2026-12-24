import 'dart:math';

import 'package:save_the_world_flutter_app/models/addtask.model.dart';
import 'package:save_the_world_flutter_app/models/autoexecute.model.dart';
import 'package:save_the_world_flutter_app/models/game.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/gamewon.modifier.dart';
import 'package:save_the_world_flutter_app/models/subtractres.model.dart';
import 'package:save_the_world_flutter_app/models/task.model.dart';
import 'package:save_the_world_flutter_app/models/task_activation.modifier.dart';

import 'game_simulator.dart';

/// Ressourcen ohne echte Untergrenze im Spiel (Faith: min -1e18, Wisdom: min
/// -infinity) - Ressource.canSubtract() blockiert dort nie. Ein Bot, der sich
/// blind auf canSubtract() verlässt, verschuldet sich unbegrenzt: in der
/// Stage-4-Diagnose (siehe PR-Historie) endete Wisdom bei -810, weil teure
/// Krisen ("Streit in der Gemeinde": 50 Wisdom, "Problematische
/// Lehrerschaft": 80 Wisdom) immer wieder "leistbar" blieben, obwohl schon
/// tief im Minus. Diese Karte definiert bot-interne Komfort-Untergrenzen, die
/// zusätzlich zur echten Spielregel gelten - rein für die Bot-Entscheidung,
/// ändert nichts an den echten Spielregeln.
const Map<String, double> _softFloor = {
  "Faith": 0.0,
  "Wisdom": 0.0,
  // Time braucht eine Reserve, sonst rutscht der Bot unter 8 (die
  // Schlafen-Kosten) und ist auf das quälend langsame Freizeit (+1/20s)
  // angewiesen, um sich zurückzukämpfen - siehe Stage-2-Diagnose: 15711
  // Klicks, weil der Bot wiederholt in diese Freizeit-Sackgasse lief statt
  // rechtzeitig zu schlafen. Gilt NICHT für die Survival-Tasks selbst
  // (siehe _survivalTasks) - die dürfen die Reserve unterschreiten, sie
  // FÜLLEN sie ja gerade wieder auf.
  "Time": 8.0,
};

/// Aufgaben, die Zeit auffüllen statt kosten - von der Time-Untergrenze
/// ausgenommen, sonst könnte Schlafen (kostet 8 Zeit) nie starten, sobald
/// Zeit knapp wird.
const Set<String> _survivalTasks = {"Schlafen", "Freizeit", "Vom Burnout erholen"};

bool affordableWithSoftFloor(Task t) {
  for (final c in t.effectiveCost) {
    final res = Game.ressources[c.name];
    if (res == null || !res.canSubtract(c)) return false;
    final floor = _softFloor[c.name];
    if (floor != null && !_survivalTasks.contains(t.name) && (res.value - c.value) < floor) return false;
  }
  return true;
}

/// Baut den vollständigen AddTask-Freischaltungsgraphen einer Stage:
/// taskName -> Namen der Tasks, die dieser Task per AddTask (im Erfolgsfall)
/// freischaltet. Erfasst beliebig lange Ketten (nicht nur direkte 1-Hop-
/// Freischalter), damit z.B. Stage 5s "Koordinatoren ausbilden" -> "Fasten
/// und Beten" -> "Offizier berufen" korrekt erkannt wird.
Map<String, List<String>> buildUnlockGraph(List<Task> allTasks) {
  final graph = <String, List<String>>{};
  for (final t in allTasks) {
    final targets = t.myModifier.whereType<AddTask>().map((m) => m.nameOfTask).toList();
    if (targets.isNotEmpty) graph[t.name] = targets;
  }
  return graph;
}

/// Kürzeste Kette von einem der aktuell erreichbaren Startknoten zum Ziel via
/// Vorwärts-BFS. Gibt den NÄCHSTEN Tasknamen zurück, der JETZT gestartet
/// werden muss, um die Kette Richtung Ziel zu bewegen (oder null, wenn das
/// Ziel von hier aus nicht erreichbar ist).
String? nextStepToward(String goal, Set<String> reachableNow, Map<String, List<String>> graph) {
  if (reachableNow.contains(goal)) return goal;

  final visited = <String>{};
  final queue = <List<String>>[];
  for (final start in reachableNow) {
    queue.add([start]);
    visited.add(start);
  }
  while (queue.isNotEmpty) {
    final path = queue.removeAt(0);
    final last = path.last;
    if (last == goal) return path[0];
    for (final next in graph[last] ?? const []) {
      if (visited.contains(next)) continue;
      visited.add(next);
      queue.add([...path, next]);
    }
  }
  return null;
}

/// Ressourcen, die für den aktuellen Meilenstein noch fehlen (Kosten minus
/// aktueller Bestand) - PRIO 4/5/6 dürfen diese nicht für Nebensächlichkeiten
/// verpulvern. Siehe Stage-2-Diagnose: "Saal suchen" hat kein RemoveTask,
/// bleibt also nach getaner Arbeit (schon längst "Saal mieten" freigeschaltet)
/// dauerhaft aktiv und leistbar - der naive Catch-all hat es immer wieder neu
/// gestartet und dabei 50 Money verbrannt, kurz bevor die 200 für "Saal
/// mieten" erreicht waren. Ein sinnloser Wettlauf mit dem eigentlichen Ziel.
Set<String> _reservedResourcesFor(Task? milestone) {
  if (milestone == null) return {};
  final reserved = <String>{};
  for (final c in milestone.cost) {
    final res = Game.ressources[c.name];
    if (res != null && res.value < c.value) reserved.add(c.name);
  }
  return reserved;
}

/// True, wenn t bei resName in Summe mehr zurückgibt als kostet - solche
/// Aufgaben dürfen die Reservierung ignorieren, weil sie ihr sogar helfen.
bool _netPositiveFor(Task t, String resName) {
  final costAmt = t.effectiveCost.where((c) => c.name == resName).fold(0.0, (p, c) => p + c.value);
  final awardAmt = t.award.where((a) => a.name == resName).fold(0.0, (p, a) => p + a.value);
  return awardAmt > costAmt;
}

/// True, wenn t bei Abschluss eine Krise (Aufgabe mit Frist, deren Verpassen
/// etwas kostet) einblendet -
/// z.B. Stage 16s Versuchung "Ich weiß es besser als der Stab", die die
/// Dauerkrise "Ohne Rückhalt im Stab" nach sich zieht. Ein aufmerksamer
/// Spieler liest die Warnung im Beschreibungstext und lässt die Finger
/// davon; der Catch-all (PRIO 5) soll solche Fallen nicht blind auslösen,
/// nur weil sie gerade billig sind (Time 4). Eine Frist allein reicht nicht:
/// "FSJler einstellen" zieht die Gehaltszahlung nach sich, deren Verpassen
/// nur die Einstellung rückgängig macht - das ist kein Grund, auf den FSJler
/// zu verzichten.
bool _spawnsCrisis(Task t, List<Task> allTasks) {
  for (final m in t.myModifier.whereType<AddTask>()) {
    if (allTasks.any((x) =>
        x.name == m.nameOfTask &&
        x.timeToSolve != double.infinity &&
        x.missed.any((y) => y is SubtractRes))) {
      return true;
    }
  }
  return false;
}

/// Folgekrise einer Versuchung: sie hält die gesunde Wachstumsaufgabe gesperrt
/// und gibt sie erst nach Lösung oder Ablauf wieder frei.
bool _isConsequence(Task t) => t.missed.any((m) => m is EnableTaskModifier);

/// Umgang mit Versuchungen (schnelles Wachstum, das eine Folgekrise nach
/// sich zieht) - siehe Stage 18/19/21.
enum TemptationStyle { resist, giveInAndRepair, giveInAndIgnore }

bool _respectsReservation(Task t, Set<String> reserved) {
  if (reserved.isEmpty) return true;
  return !t.effectiveCost.any((c) =>
      reserved.contains(c.name) &&
      !t.bypassReservationResources.contains(c.name) &&
      !_netPositiveFor(t, c.name));
}


/// True, wenn t (direkt oder über eine AutoExecuteModifier-Automation, die t
/// beim Abschluss registriert) irgendeine der genannten Ressourcen dauerhaft
/// drained - unabhängig vom einmaligen cost/award. Ein Task kann für seine
/// Ziel-Ressource "netto positiv" sein und trotzdem einen späteren, ewig
/// laufenden Drain auf eine ANDERE, für dasselbe Ziel benötigte Ressource
/// auslösen (siehe Stage-15-Diagnose: "Zur Aktivistenorganisation werden" ist
/// netto positiv für Publicity, registriert aber einen dauerhaften
/// Faith-Drain, der das Faith-Ziel desselben Meilensteins unerreichbar
/// macht). Der einmalige cost/award-Vergleich sieht diese Falle nie.
bool _startsAutomationDraining(Task t, Set<String> resourceNames) {
  for (final m in t.myModifier) {
    if (m is AutoExecuteModifier) {
      for (final inner in m.modifiers) {
        if (inner is SubtractRes) {
          for (final r in inner.ressources) {
            if (resourceNames.contains(r.name)) return true;
          }
        }
      }
    }
  }
  return false;
}

/// Startet für [t] (noch nicht leistbar) die besten Erzeuger der fehlenden
/// Ressourcen und gibt alles zurück, was dafür gerade knapp ist.
Set<String> _gatherFor(GameSimulator sim, List<Task> idle, Task t) {
  // Nicht leistbar: fehlende Ressourcen gezielt auffüllen statt zu warten.
  // Alle für DIESES Ziel aktuell knappen Ressourcen auf einmal ermitteln -
  // ein Erzeuger, der eine davon kostet, während er eine andere liefert,
  // frisst sich selbst ins Bein (siehe Stage-11-Diagnose: "Gesellschaftliche
  // Präsenz zeigen" ist netto positiv für Publicity, kostet aber 50 Wisdom -
  // genau die Ressource, die für denselben Meilenstein ebenfalls knapp war
  // und nie über ~250 hinauswuchs, weil sie ständig wieder in Publicity
  // umgewandelt wurde).
  final shortForGoal = <String>{};
  for (final c in t.effectiveCost) {
    final res = Game.ressources[c.name];
    final floor = _softFloor[c.name] ?? res?.min ?? 0.0;
    if (res == null || (res.value - c.value) < floor) shortForGoal.add(c.name);
  }

  for (final cost in t.effectiveCost) {
    if (!shortForGoal.contains(cost.name)) continue;
    // NUR echte Netto-Erzeuger dieser Ressource in Frage kommen lassen -
    // sonst kann ein Task mit hohem Brutto-Award, aber noch höheren
    // eigenen Kosten (z.B. "Offiziersarbeit koordinieren": kostet 100
    // Wisdom, bringt nur 50 zurück) als "Erzeuger" gewählt werden und
    // genau die Ressource weiter auffressen, die hier aufgebaut werden
    // soll (siehe Stage-7-Diagnose: Wisdom pendelte ewig unter 500).
    final generators = idle
        .where((g) =>
            g.award.any((a) => a.name == cost.name) &&
            _netPositiveFor(g, cost.name) &&
            !g.effectiveCost.any((gc) => gc.name != cost.name && shortForGoal.contains(gc.name)) &&
            !_startsAutomationDraining(g, shortForGoal) &&
            // Stage 16: "Ich weiß es besser als der Stab" ist der beste
            // Money-"Erzeuger" (500k für Time 4) - und zieht die
            // Dauerkrise "Ohne Rückhalt im Stab" samt Faith-Drain nach sich.
            !_spawnsCrisis(g, sim.game.allTasks))
        .toList()
      ..sort((a, b) {
        final va = a.award.firstWhere((x) => x.name == cost.name).value;
        final vb = b.award.firstWhere((x) => x.name == cost.name).value;
        return vb.compareTo(va);
      });
    bool started = false;
    for (final g in generators) {
      if (affordableWithSoftFloor(g)) {
        sim.startTask(g);
        started = true;
        break;
      }
    }
    // Keiner der Erzeuger war leistbar - meist weil eine WEITERE Ressource
    // (typischerweise Time) gerade knapp ist. Auch die zusätzlich als knapp
    // melden, sonst verhungert der Erzeuger selbst an genau dieser
    // Ressource, weil PRIO 3/4/5 sie parallel für andere (oft geerbte
    // WARTUNG-)Aufgaben verbrauchen, bevor der Erzeuger je an der Reihe war
    // (siehe Stage-15-Diagnose: der beste Wisdom-Erzeuger scheiterte an
    // Time, das dutzende geerbte Aufgaben aus früheren Stages jede Runde
    // neu aufbrauchten).
    if (!started && generators.isNotEmpty) {
      final top = generators.first;
      for (final gc in top.effectiveCost) {
        final res = Game.ressources[gc.name];
        final floor = _softFloor[gc.name] ?? res?.min ?? 0.0;
        if (res == null || (res.value - gc.value) < floor) shortForGoal.add(gc.name);
      }
    }
  }
  return shortForGoal;
}

/// Versucht, den nächsten Schritt Richtung Ziel zu starten. Fehlt eine
/// Kosten-Ressource, wird gezielt der beste (soft-floor-leistbare) Erzeuger
/// dieser Ressource gestartet, statt einfach abzuwarten.
///
/// Gibt die Ressourcen zurück, die für den GERADE VERFOLGTEN Schritt aktuell
/// zu knapp sind ("shortForGoal") - der Aufrufer nutzt das, um dieselben
/// Ressourcen auch vor PRIO 3/4/5 zu schützen (siehe Stage-15-Diagnose unten).
Set<String> _pursueGoal(GameSimulator sim, List<Task> idle, String goalName, Map<String, List<String>> graph) {
  final reachableNow = idle.map((t) => t.name).toSet();
  final nextName = nextStepToward(goalName, reachableNow, graph);
  if (nextName == null) return {};

  final matches = idle.where((t) => t.name == nextName);
  for (final t in matches) {
    if (affordableWithSoftFloor(t)) {
      sim.startTask(t);
      continue;
    }
    return _gatherFor(sim, idle, t);
  }
  return {};
}

/// Einheitliche, ressourcen- und ketten-bewusste Spielpolitik. Ersetzt die
/// alte Aufteilung "Normal" (1-Hop-Freischalter-Erkennung, blinde
/// Krisen-Bezahlung) / "Optimal" (keine Krisen-Behandlung), die beide an der
/// Stage-4/5-Diagnose scheiterten: der Bot bezahlte Krisen unabhängig von der
/// Leistbarkeit (Wisdom-Verschuldung bis -810) und erkannte mehrstufige
/// Freischaltungsketten nicht, wodurch der eigentliche Meilenstein nie
/// gestartet wurde.
///
/// Prioritäten pro Entscheidungsrunde (mehrere parallel startbare Aufgaben
/// werden auch parallel gestartet, wie zuvor):
/// 1. Überleben (Zeit) - Schlafen, sonst Freizeit/Vom Burnout erholen.
/// 2. Krisen NUR lösen, wenn wirklich leistbar (soft floor) - sonst lieber
///    den (meist einmaligen) Verpasst-Preis zahlen als sich zu verschulden.
/// 3. Meilenstein-Kette per Graph-Rückwärtssuche (beliebig viele Hops).
/// 4. Mitgliederwachstum, falls noch nicht am Limit.
/// 5. Alles andere Sinnvolle (füllt u.a. Faith/Wisdom via Bibellesen/Beten
///    wieder auf, was PRIO 2/3 in einer späteren Runde wieder leistbar macht).
class SmartPolicy {
  bool _regeneratingTime = false;
  Map<String, List<String>>? _cachedGraph;
  List<Task>? _cachedGraphFor;

  /// Behandelt Zufallskrisen wie ein "normaler" Spieler - kann für den
  /// deterministischen Speedrun-Vergleichslauf abgeschaltet werden (dort
  /// laufen wegen includeRandomEvents:false ohnehin keine Krisen).
  final bool handleCrises;

  final TemptationStyle temptations;

  SmartPolicy({this.handleCrises = true, this.temptations = TemptationStyle.resist});

  Map<String, List<String>> _graphFor(GameSimulator sim) {
    if (!identical(_cachedGraphFor, sim.game.allTasks)) {
      _cachedGraph = buildUnlockGraph(sim.game.allTasks);
      _cachedGraphFor = sim.game.allTasks;
    }
    return _cachedGraph!;
  }

  void call(GameSimulator sim) {
    final idle = Game.tasks.where((t) => t.enabled && !sim.isRunning(t)).toList();
    if (idle.isEmpty) return;

    final time = Game.ressources["Time"]?.value ?? 0.0;
    final memberRes = Game.ressources["Member"];
    final atMemberCap = memberRes != null && memberRes.value >= memberRes.max;

    // PRIO 1: Zeit - ohne Zeit läuft nichts, auch nicht optimal.
    if (time < 8.0 || (time < 16.0 && _regeneratingTime)) {
      _regeneratingTime = true;
      bool started = false;
      for (final name in ["Schlafen", "Freizeit", "Vom Burnout erholen"]) {
        for (final t in idle.where((x) => x.name == name)) {
          if (affordableWithSoftFloor(t)) {
            sim.startTask(t);
            started = true;
          }
        }
      }
      if (started) return;
    } else {
      _regeneratingTime = false;
    }

    // PRIO 2: Meilenstein-Kette zuerst, beliebig viele Hops. WICHTIG: vor
    // den Krisen - sonst kannibalisieren wiederkehrende Krisen genau die
    // Ressource (z.B. Wisdom), die für den Meilenstein in großer Menge
    // gespart werden muss, bevor sie je die nötige Summe erreicht (siehe
    // Stage-4-Diagnose: Wisdom blieb dauerhaft nahe der Komfort-Untergrenze
    // hängen, weil Krisen sie sofort wieder abgriffen).
    final notDone = sim.game.allTasks.where((t) => !sim.game.completedOnceTasks.contains(t.name));
    final milestone = notDone.where((t) => t.isMilestone).toList();
    // Letzte Stage: nach dem Meilenstein ist der eigentliche Abschluss die
    // GameWon-Aufgabe ("Auf die Wiederkunft warten", Time 16) - ohne sie als
    // Ziel würde PRIO 5 die Zeit laufend für Kleinkram ausgeben und die
    // nötigen 16+8 (Soft-Floor) nie zusammen haben (Stage-32-Diagnose).
    final gameWon = notDone.where((t) => t.myModifier.any((m) => m is GameWonModifier)).toList();
    final milestoneTask = milestone.isNotEmpty ? milestone.first : (gameWon.isNotEmpty ? gameWon.first : null);
    final reserved = _reservedResourcesFor(milestoneTask);
    if (milestoneTask != null) {
      // Ressourcen, die für den GERADE VERFOLGTEN Zwischenschritt knapp sind,
      // zusätzlich reservieren - sonst räumt PRIO 5s "starte alles Leistbare"
      // genau diese Ressourcen leer, bevor der eigentlich nötige Erzeuger an
      // der Reihe war (siehe Stage-15-Diagnose: dutzende geerbte WARTUNG-
      // Aufgaben aus früheren Stages verbrauchten Time/Wisdom jede Runde neu,
      // bevor "Weltweite Kampagne planen" - die 1000 Wisdom braucht - je eine
      // Chance bekam. "Time" landet hier besonders oft, weil so gut wie jeder
      // Erzeuger Time kostet).
      reserved.addAll(_pursueGoal(sim, idle, milestoneTask.name, _graphFor(sim)));
    }

    // PRIO 3: Krisen - nur lösen, wenn wirklich leistbar (die Meilenstein-
    // Verfolgung oben hat schon zugegriffen, falls die Ressource knapp war)
    // UND ohne die für den Meilenstein reservierten Ressourcen anzugreifen
    // (_respectsReservation macht für explizit als Task.bypassReservation
    // markierte Aufgaben eine bewusste Ausnahme - siehe Feldkommentar dort).
    // Für offene, noch nicht bezahlbare Krisen sammelt und spart der Bot wie
    // ein Spieler: deren fehlende Ressourcen sind für PRIO 4/5 tabu. Ohne das gab er jede
    // kleine Weisheits-Portion sofort für billige geerbte Aufgaben aus, und
    // Krisen mit 150-200 Weisheit liefen hundertfach ab (Stage-10-Diagnose:
    // 430 verpasste Krisen, Mitglieder 1.800 -> 8). Verdeckt wurde das bis
    // dahin vom Dauer-Button "Der Heilige Geist möchte wirken".
    final saveFor = {...reserved};
    if (handleCrises) {
      final open = idle
          .where((x) => x.timeToSolve != double.infinity)
          // Den FSJler einmal zu bezahlen genügt, danach läuft keine Frist
          // mehr - weitere Zahlungen sind eine normale Aufgabe (PRIO 5).
          .where((x) => sim.hasOpenDeadline(x))
          .where((x) => temptations != TemptationStyle.giveInAndIgnore || !_isConsequence(x))
          .toList();
      // Erst lösen, was sofort geht, dann für den Rest sammeln - sonst
      // verbraucht das Sammeln bei begrenzter Klickzahl jeden Klick und selbst
      // kostenlose Momente wie "Der Heilige Geist möchte wirken" verstreichen.
      final payable = open.where(affordableWithSoftFloor).toList();
      for (final t in payable) {
        if (_respectsReservation(t, reserved)) sim.startTask(t);
      }
      for (final t in open.where((t) => !payable.contains(t))) {
        saveFor.addAll(_gatherFor(sim, idle, t));
      }
    }

    // PRIO 4: Mitgliederwachstum, falls noch nicht am Limit.
    if (!atMemberCap) {
      final growth = idle
          .where((t) => t.award.any((a) => a.name == "Member"))
          .where((t) => temptations != TemptationStyle.resist || !_spawnsCrisis(t, sim.game.allTasks))
          .toList()
        ..sort((a, b) {
          final ma = a.award.where((x) => x.name == "Member").fold(0.0, (p, x) => p + x.value);
          final mb = b.award.where((x) => x.name == "Member").fold(0.0, (p, x) => p + x.value);
          return mb.compareTo(ma);
        });
      for (final t in growth) {
        if (_respectsReservation(t, saveFor) && affordableWithSoftFloor(t)) sim.startTask(t);
      }
    }

    // PRIO 5: alles andere Sinnvolle, damit nichts brachliegt - füllt u.a.
    // Faith/Wisdom via Bibellesen/Beten wieder auf. Respektiert dieselbe
    // Reservierung, sonst verpuffen Meilenstein-Ersparnisse hier.
    for (final t in idle) {
      if (sim.isRunning(t)) continue;
      if (_spawnsCrisis(t, sim.game.allTasks)) continue;
      if (_respectsReservation(t, saveFor) && affordableWithSoftFloor(t)) sim.startTask(t);
    }
  }
}

/// Gemütlicher Spieler: tut immer nur EINE Sache, und zwar die wichtigste.
/// SmartPolicy startet pro Runde alles, was geht (~70 Klicks/min) - das schafft
/// kein Mensch, und Preise, die nur sie bezahlen kann, würden normale Spieler
/// ausbremsen. Diese Spielweise prüft, dass man auch mit [clickGapMs] Abstand
/// (20 Klicks/min) gut vorankommt.
class RelaxedPolicy {
  static const double clickGapMs = 3000.0;
  double _nextClickMs = 0.0;

  void call(GameSimulator sim) {
    if (sim.nowMs < _nextClickMs) return;
    final pick = _choose(sim);
    if (pick == null) return;
    sim.startTask(pick);
    _nextClickMs = sim.nowMs + clickGapMs;
  }

  Task? _choose(GameSimulator sim) {
    final startable = Game.tasks.where((t) => t.enabled && !sim.isRunning(t)).toList();
    // Der nächste Schritt zum Meilenstein darf eine Frist auslösen (Stage 28:
    // "Gespräche mit anderen christlichen Organisationen suchen"), alles
    // andere mit solchen Folgen lässt der Spieler liegen.
    final goalStep = _nextGoalStep(sim, startable);
    final idle = startable.where((t) => t == goalStep || !_spawnsCrisis(t, sim.game.allTasks)).toList();
    final affordable = idle.where(affordableWithSoftFloor).toList();
    Task? first(Iterable<Task> tasks) => tasks.isEmpty ? null : tasks.first;

    if ((Game.ressources["Time"]?.value ?? 0.0) < 14.0) {
      final rest = first(affordable.where((t) => t.name == "Schlafen")) ??
          first(affordable.where((t) => _survivalTasks.contains(t.name)));
      if (rest != null) return rest;
    }

    final crises = idle.where(sim.hasOpenDeadline).toList();
    final crisis = first(affordable.where(crises.contains));
    if (crisis != null) return crisis;

    // Läuft eine Frist, für die noch etwas fehlt, geht das vor.
    for (final crisis in crises) {
      final source = _bestSourceFor(crisis, affordable);
      if (source != null) return source;
    }

    if (goalStep != null) {
      if (affordable.contains(goalStep)) return goalStep;
      if (_missingFor(goalStep).difference({"Time"}).isEmpty) {
        // Es fehlt nur noch Zeit - ausruhen statt sie anderweitig auszugeben.
        return first(affordable.where((t) => t.name == "Schlafen"));
      }
    }

    // Was offene Krisen noch brauchen, geht nicht für anderes drauf.
    final saving = {for (final t in crises) ..._missingFor(t)}..remove("Time");
    final member = Game.ressources["Member"]!;
    final growth = member.value >= member.max
        ? <Task>[]
        : (idle
            .where((t) => t.award.any((a) => a.name == "Member" && a.value >= 1.0))
            .where((t) => !t.effectiveCost.any((c) => saving.contains(c.name)))
            .toList()
          ..sort((a, b) => _award(b, "Member").compareTo(_award(a, "Member"))));
    if (growth.isNotEmpty && affordable.contains(growth.first)) return growth.first;

    for (final wish in [if (goalStep != null) goalStep, ...growth.take(1)]) {
      final source = _bestSourceFor(wish, affordable);
      if (source != null) return source;
    }

    // Nichts drängt: reihum, was schon am längsten nicht dran war.
    affordable.sort((a, b) => sim.lastStartMs(a).compareTo(sim.lastStartMs(b)));
    return first(affordable);
  }

  Task? _nextGoalStep(GameSimulator sim, List<Task> idle) {
    final open = sim.game.allTasks.where((t) => !sim.game.completedOnceTasks.contains(t.name));
    final goals = [
      ...open.where((t) => t.isMilestone),
      ...open.where((t) => t.myModifier.any((m) => m is GameWonModifier)),
    ];
    if (goals.isEmpty) return null;
    final step = nextStepToward(
        goals.first.name, idle.map((t) => t.name).toSet(), buildUnlockGraph(sim.game.allTasks));
    final matches = idle.where((t) => t.name == step);
    return matches.isEmpty ? null : matches.first;
  }

  Set<String> _missingFor(Task t) => {
        for (final c in t.effectiveCost)
          if (Game.ressources[c.name]!.value - c.value < (_softFloor[c.name] ?? 0.0)) c.name,
      };

  /// Die bezahlbare Aufgabe, die [wish] am schnellsten näher bringt: Geld und
  /// Ansehen kommen später fast von selbst, bei Glauben zählt jeder Klick.
  /// Verglichen wird, welchen Teil der Lücke ein Klick schließt - unabhängig
  /// davon, in welcher Reihenfolge die Kosten notiert sind.
  Task? _bestSourceFor(Task wish, List<Task> affordable) {
    Task? best;
    double bestShare = 0.0;
    for (final cost in wish.effectiveCost) {
      final gap = cost.value + (_softFloor[cost.name] ?? 0.0) - Game.ressources[cost.name]!.value;
      if (gap <= 0) continue;
      for (final t in affordable.where((t) => _netPositiveFor(t, cost.name))) {
        final share = min(1.0, _yield(t, cost.name) / gap);
        if (share <= bestShare) continue;
        best = t;
        bestShare = share;
      }
    }
    return best;
  }

  /// Ertrag je Aufwand: ein Klick plus die Zeit, die später erschlafen werden
  /// muss. So liest der Spieler lieber dreimal in der Bibel (Zeit 1), als eine
  /// große Aufgabe für Zeit 10 zu starten.
  double _yield(Task t, String resource) {
    double cost(String name) =>
        t.effectiveCost.where((c) => c.name == name).fold(0.0, (sum, c) => sum + c.value);
    return (_award(t, resource) - cost(resource)) / (1.0 + cost("Time") / 8.0);
  }

  double _award(Task t, String resource) =>
      t.award.where((a) => a.name == resource).fold(0.0, (sum, a) => sum + a.value);
}

/// Alte Namen bleiben als dünne Aliase erhalten, damit bestehende Aufrufer
/// (goal_directed_simulation_test.dart) unverändert bleiben können: "Normal"
/// simuliert echtes Spielerlebnis inkl. Krisen, "Optimal" ist der
/// deterministische Speedrun-Vergleichslauf ohne Krisenbehandlung (der ohne
/// includeRandomEvents:false ohnehin keine Krisen sehen sollte).
class NormalPolicy extends SmartPolicy {
  NormalPolicy() : super(handleCrises: true);
}

class OptimalPolicy extends SmartPolicy {
  OptimalPolicy() : super(handleCrises: false);
}
