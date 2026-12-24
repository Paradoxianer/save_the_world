import 'dart:math';

import 'package:collection/collection.dart';
import 'package:save_the_world_flutter_app/models/autoexecute.model.dart';
import 'package:save_the_world_flutter_app/models/game.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/removetask.model.dart';
import 'package:save_the_world_flutter_app/models/task.model.dart';
import 'package:save_the_world_flutter_app/models/weighted_random_event.model.dart';

/// Ein Balancing-Simulator mit virtueller Uhr statt echtem Flutter-Ticker.
///
/// WARUM NICHT die echten Task.start()/AnimationController-Mechanik nutzen?
/// In einem reinen `test()`-Block (ohne WidgetTester.pump()) feuert der an
/// SchedulerBinding gebundene Ticker nie von selbst. Der frühere Bot
/// (game_simulation_test.dart, entfernt) rief deshalb Task.finished() sofort
/// auf - ohne Dauer und ohne Automatisierungen. Dieser Simulator modelliert
/// dagegen echte Dauer,
/// Krisen-Fristen (timeToSolve) und Automatisierungs-Intervalle
/// (AutoExecuteModifier) über eine eigene Ereignis-Warteschlange mit
/// virtueller Zeit, statt alles synchron/instant zu behandeln.
///
/// Wiederverwendet werden die ECHTEN Game/Task/Modifier-Objekte und ihre
/// echte modify()-Logik (AddTask, RemoveTask, SetMax, MultiplyRes, ...) -
/// nur AutoExecuteModifier wird speziell behandelt, weil es intern einen
/// echten (wall-clock-gebundenen) Timer.periodic startet, den wir hier durch
/// unsere eigene virtuelle Wiederholung ersetzen.
class GameSimulator {
  final Game game;
  final Random? random;

  double nowMs = 0.0;
  int clicks = 0;

  /// Ereignis-Warteschlange als Heap: bei hunderten parallel laufenden
  /// Automatisierungs-Ketten (siehe "Strategische Sitzung einberufen") liegen
  /// dauerhaft ~1000 Ereignisse an - ein Sort pro Schritt wäre O(n log n) je
  /// Ereignis. Gleichzeitige Ereignisse werden über die Einfüge-Reihenfolge
  /// (seq) deterministisch FIFO abgearbeitet.
  final HeapPriorityQueue<_SimEvent> _events = HeapPriorityQueue<_SimEvent>((a, b) {
    final byTime = a.dueMs.compareTo(b.dueMs);
    return byTime != 0 ? byTime : a.seq.compareTo(b.seq);
  });
  int _eventSeq = 0;

  /// Tasknamen, die aktuell "laufen" (Kosten schon bezahlt, Ergebnis kommt
  /// erst bei Fertigstellung) - verhindert Doppelstart desselben Tasks,
  /// analog zu `controller.status != AnimationStatus.forward`.
  final Set<String> runningTaskNames = {};

  /// Laufende Krisen-Fristen: Taskname -> Nummer des gültigen Miss-Events.
  /// Ein überholtes Event (Task wurde gestartet, entfernt oder neu angelegt)
  /// trägt eine alte Nummer und verpufft.
  final Map<String, int> _deadlines = {};
  int _deadlineSeq = 0;

  /// Tasks, die zwar eine Frist haben, sie in ihrem AKTUELLEN Dasein aber
  /// schon hinter sich haben (gestartet oder verpasst, ohne sich zu
  /// entfernen). Im echten Spiel startet nur Task.init() - also das Anlegen -
  /// eine Frist. Sobald der Task verschwindet, gilt sie beim nächsten
  /// Auftauchen wieder.
  final Set<String> _deadlineSpent = {};

  // --- Messwerte für Balancing-Auswertungen (kumulativ, siehe resetStats) ---
  Map<String, int> startsByTask = {};
  Map<String, int> missesByTask = {};

  /// Veränderung je Ressource nach Quelle: "task:", "auto:", "miss:", "cost:".
  Map<String, Map<String, double>> deltaByResource = {};
  Map<String, double> get memberDeltaBySource => deltaByResource["Member"] ?? {};
  double? milestoneAtMs;
  final Map<AutoExecuteModifier, String> _automationOwner = {};

  Map<String, double> _snapshot() => Game.ressources.map((name, r) => MapEntry(name, r.value));

  void _record(String source, Map<String, double> before) {
    Game.ressources.forEach((name, r) {
      final delta = r.value - (before[name] ?? 0.0);
      if (delta == 0) return;
      final sources = deltaByResource[name] ??= {};
      sources[source] = (sources[source] ?? 0) + delta;
    });
  }

  /// Setzt die Messwerte zurück (z.B. beim Wechsel in die nächste Stage).
  void resetStats() {
    startsByTask = {};
    missesByTask = {};
    deltaByResource = {};
    milestoneAtMs = null;
  }

  final List<String> log = [];
  bool deadlock = false;
  String? deadlockReason;

  /// Zeitstempel (virtuelle ms), zu denen ein ressourcengewichtetes Event
  /// (siehe AddToRandom mit resourceName/resourceThreshold) tatsächlich
  /// gefeuert hat - fürs Balancing/Probing der Schwellenwerte.
  final Map<String, List<double>> weightedEventFireLog = {};

  /// Für zusammenhängende Mehr-Stage-Läufe (runStage() mehrfach auf derselben
  /// Instanz, siehe ContinuousPlaythrough): der Krisen-Roll wird NUR einmal
  /// geplant und liest bei jedem Tick den AKTUELLEN Stand hier, statt bei
  /// jedem runStage()-Aufruf einen weiteren, unabhängigen Roll-Timer auf die
  /// alten (dann veralteten) Werte draufzupacken.
  int _currentStageIndex = 0;
  List<String> _currentRandomTaskNames = const [];
  bool _rollsScheduled = false;

  GameSimulator(this.game, {this.random});

  /// Diagnose-Schalter (siehe _diag_probe_test.dart) - loggt jeden
  /// startTask()-Aufruf mit Zeitstempel. Bleibt false in allen normalen
  /// Testläufen, keine Auswirkung auf reguläre Suiten.
  static bool debugLogStarts = false;

  bool isRunning(Task t) => runningTaskNames.contains(t.name);

  bool hasOpenDeadline(Task t) => _deadlines.containsKey(t.name);

  final Map<String, double> _lastStartMs = {};
  double lastStartMs(Task t) => _lastStartMs[t.name] ?? double.negativeInfinity;

  bool canAfford(Task t) =>
      t.effectiveCost.every((c) => Game.ressources[c.name]?.canSubtract(c) ?? false);

  /// Initiale Bestückung einer Stage - analog zu Game.initStage(), aber ohne
  /// die echte Animation/Controller-Initialisierung anzustoßen.
  void seedActiveTasks(List<String> activeTaskNames) {
    for (final name in activeTaskNames) {
      final found = game.getTask(name);
      if (found == null) continue;
      if (found.once && game.completedOnceTasks.contains(found.name)) continue;
      if (Game.tasks.any((t) => t.name == found.name)) continue;
      game.addTask(found, needInit: false);
    }
    _reconcileTimeToSolve();
  }

  /// Nach jedem Ereignis: neu hinzugekommene Tasks mit timeToSolve brauchen
  /// ein virtuelles Miss-Event, das die echte init()-Kette (Ticker-basiert)
  /// hier nie bekommen hätte.
  void _reconcileTimeToSolve() {
    final present = Game.tasks.map((t) => t.name).toSet();
    _deadlines.removeWhere((name, _) => !present.contains(name));
    _deadlineSpent.removeWhere((name) => !present.contains(name) && !runningTaskNames.contains(name));

    for (final t in List<Task>.from(Game.tasks)) {
      if (t.timeToSolve == double.infinity) continue;
      if (_deadlines.containsKey(t.name) || _deadlineSpent.contains(t.name)) continue;
      final id = ++_deadlineSeq;
      _deadlines[t.name] = id;
      _schedule(nowMs + t.timeToSolve, () => _handleMiss(t, id));
    }
  }

  void _schedule(double dueMs, void Function() run) {
    _events.add(_SimEvent(dueMs, _eventSeq++, run));
  }

  void startTask(Task t) {
    if (isRunning(t) || !canAfford(t)) return;
    _lastStartMs[t.name] = nowMs;
    final cost = t.effectiveCost;
    if (debugLogStarts) {
      final timeBefore = Game.ressources["Time"]?.value ?? 0.0;
      // ignore: avoid_print
      print("[start] t=${nowMs.toStringAsFixed(0)} '${t.name}' "
          "cost=${cost.map((c) => '${c.name}:${c.value}').join(',')} timeBefore=$timeBefore");
    }
    final before = _snapshot();
    for (final c in cost) {
      Game.ressources[c.name]?.subtract(c);
    }
    _record("cost:${t.name}", before);
    clicks++;
    startsByTask[t.name] = (startsByTask[t.name] ?? 0) + 1;
    runningTaskNames.add(t.name);
    _deadlineSpent.add(t.name); // "in Arbeit" - Frist zaehlt nicht mehr
    _deadlines.remove(t.name);
    final duration = t.duration;
    _schedule(nowMs + duration, () => _handleComplete(t));
  }

  void _handleComplete(Task t) {
    runningTaskNames.remove(t.name);
    // Auch wenn die Aufgabe inzwischen verschwunden ist, zahlt sie wie im
    // echten Spiel noch aus - die Arbeit war ja schon getan.
    if (t.once) game.markOnceCompleted(t.name);
    if (t.isMilestone) milestoneAtMs = nowMs;
    final before = _snapshot();

    for (final m in t.myModifier) {
      if (m is AutoExecuteModifier) {
        _automationOwner[m] = t.name;
        _scheduleAutomation(m);
      } else {
        m.modify();
      }
    }
    for (final a in t.award) {
      Game.ressources[a.name]?.add(a);
    }
    _record("task:${t.name}", before);
    if (t.once) {
      game.removeTask(t);
    }
    _reconcileTimeToSolve();
  }

  void _handleMiss(Task t, int deadlineId) {
    if (_deadlines[t.name] != deadlineId) return; // gestartet oder neu angelegt
    _deadlines.remove(t.name);
    if (!Game.tasks.contains(t)) return; // laengst anderweitig geloest
    missesByTask[t.name] = (missesByTask[t.name] ?? 0) + 1;
    if (debugLogStarts) {
      // ignore: avoid_print
      print("[miss] t=${nowMs.toStringAsFixed(0)} '${t.name}' ${_resSnapshot()}");
    }
    final before = _snapshot();
    for (final m in t.missed) {
      m.modify();
    }
    _record("miss:${t.name}", before);
    // Bleibt der Task stehen, ohne sich neu anzulegen, läuft wie im echten
    // Spiel keine zweite Frist an.
    if (!t.missed.whereType<RemoveTask>().any((m) => m.nameOfTask == t.name)) _deadlineSpent.add(t.name);
    _reconcileTimeToSolve();
  }

  /// Eine Automatisierung läuft als EIN Ereignis-Strang pro Instanz, dessen
  /// Wirkung mit automation.activationCount skaliert - genau wie im echten
  /// Spiel (siehe AutoExecuteModifier.modify()): eine erneute Aktivierung
  /// derselben wiederholbaren Aufgabe erhöht nur den Zähler, statt eine
  /// weitere parallele Kette zu starten.
  final Set<AutoExecuteModifier> _runningAutomations = {};

  void _scheduleAutomation(AutoExecuteModifier automation) {
    final double intervalMs = automation.intervalMs.toDouble();
    if (intervalMs <= 0) return;
    automation.activationCount++;
    if (!_runningAutomations.add(automation)) return; // laeuft schon - Tick nutzt neuen Zaehlerstand

    void tick() {
      final before = _snapshot();
      for (int i = 0; i < automation.activationCount; i++) {
        for (final m in automation.modifiers) {
          m.modify();
        }
      }
      _record("auto:${_automationOwner[automation]}", before);
      _schedule(nowMs + intervalMs, tick);
    }

    _schedule(nowMs + intervalMs, tick);
  }

  /// Reale Zufalls-Logik aus Game.updateGame() nachgebildet, aber mit
  /// eigenem, optional geseedetem Random statt dart:math.Random() direkt -
  /// fuer reproduzierbare "normale" Laeufe. Liest _currentStageIndex/
  /// _currentRandomTaskNames LIVE statt eine Momentaufnahme zu erfassen -
  /// bei zusammenhängenden Mehr-Stage-Läufen (runStage() mehrfach auf
  /// derselben Instanz) würden sonst mehrere Roll-Timer mit je veralteten
  /// Ständen parallel weiterlaufen.
  void _rollRandomCrisis() {
    const double randDurationMs = 10000.0;
    void roll() {
      final pool = _currentRandomTaskNames;
      final prob = _currentStageIndex == 1 ? 15 : 5;
      final r = (random ?? Random()).nextInt(prob);
      if (r == 1 && pool.isNotEmpty) {
        final pick = pool[(random ?? Random()).nextInt(pool.length)];
        final found = game.getTask(pick);
        if (found != null &&
            !(found.once && game.completedOnceTasks.contains(found.name)) &&
            !Game.tasks.any((t) => t.name == found.name)) {
          game.addTask(found, needInit: false);
          _reconcileTimeToSolve();
        }
      }
      _schedule(nowMs + randDurationMs, roll);
    }

    _schedule(nowMs + randDurationMs, roll);
  }

  /// Bildet die ressourcengewichtete Roll-Logik aus Game.updateGame() nach
  /// (siehe AddToRandom mit resourceName/resourceThreshold): eigener,
  /// unabhängiger Wurf pro registriertem Event, Chance = Ressourcenwert /
  /// Schwelle (gedeckelt auf 1.0), gleiche Tick-Kadenz wie der Krisen-Roll.
  void _rollWeightedEvents() {
    const double randDurationMs = 10000.0;
    void roll() {
      for (final entry in game.weightedRandomEvents.entries) {
        if (Game.tasks.any((t) => t.name == entry.key)) continue;
        final WeightedRandomEvent w = entry.value;
        final double resVal = Game.ressources[w.resourceName]?.value ?? 0.0;
        final double chance = (resVal / w.threshold).clamp(0.0, 1.0);
        if ((random ?? Random()).nextDouble() < chance) {
          final found = game.getTask(entry.key);
          if (found != null && !(found.once && game.completedOnceTasks.contains(found.name))) {
            game.addTask(found, needInit: false);
            weightedEventFireLog.putIfAbsent(entry.key, () => []).add(nowMs);
            _reconcileTimeToSolve();
          }
        }
      }
      _schedule(nowMs + randDurationMs, roll);
    }

    _schedule(nowMs + randDurationMs, roll);
  }

  /// Führt die Simulation für EINE Stage aus, bis das Ziel (Member-Schwelle
  /// überschritten) erreicht ist, ein Deadlock erkannt wird, oder die
  /// virtuelle Zeit-Obergrenze überschritten wird.
  ///
  /// [includeRandomEvents] steuert, ob Zufalls-Krisen mitsimuliert werden
  /// (an für den "normalen" Lauf, aus für den deterministischen "optimalen"
  /// Speedrun-Lauf).
  SimStageResult runStage({
    required int stageIndex,
    required List<String> activeTaskNames,
    required List<String> randomTaskNames,
    required double memberThreshold,
    required void Function(GameSimulator) decide,
    bool includeRandomEvents = true,
    double hardCapMs = 3 * 60 * 60 * 1000, // 3 virtuelle Stunden Notbremse
    double decisionIntervalMs = 1000.0,
    int maxEventsWithoutTimeAdvance = 50000,
    bool verbose = false,
  }) {
    _currentStageIndex = stageIndex;
    _currentRandomTaskNames = randomTaskNames;
    // Echtes Game.stage mitziehen - der Simulator ruft initStage() bewusst
    // nicht auf (siehe Klassenkommentar), daher blieb dieses Feld sonst für
    // den ganzen Lauf auf dem Konstruktor-Default stehen. Ohne diese Zeile
    // lief z.B. die Krisen-Verjährung in Game.addTask() (stage - firstSeen)
    // ins Leere, weil "stage" nie über 0 hinauskam.
    game.stage = stageIndex;
    // Stage-scoped wie in initStage(): Gewichtungen aus der vorigen Stage
    // gelten nicht automatisch weiter in der neuen.
    game.weightedRandomEvents.clear();
    game.handOverTasks(stageIndex);
    seedActiveTasks(activeTaskNames);
    if (includeRandomEvents && !_rollsScheduled) {
      _rollsScheduled = true;
      _rollRandomCrisis();
      _rollWeightedEvents();
    }

    // hardCapMs ist eine Notbremse GEGEN DIESE EINE STAGE (Endlos-Loop-Schutz),
    // kein Budget für den gesamten Durchlauf - nowMs läuft bei zusammenhängenden
    // Mehr-Stage-Läufen (ContinuousPlaythrough) über runStage()-Aufrufe hinweg
    // weiter. Ohne diesen Stage-relativen Vergleich hätten spätere Stages immer
    // weniger von den 3 Stunden übrig, bis irgendwann gar keine Zeit mehr bleibt
    // - das sah wie ein Balancing-Deadlock der späten Stage aus, war aber nur
    // der aufgebrauchte Rest des Budgets früherer Stages (siehe Stage-15-
    // Diagnose: Stage 9-14 allein verbrauchten schon ~172 der 180 Minuten).
    final stageStartMs = nowMs;
    int steps = 0;
    // Entscheidungen laufen in einem festen virtuellen Takt (wie ein Mensch,
    // der höchstens etwa einmal pro Sekunde klickt) - NICHT nach jedem
    // Ereignis. Sonst hängt die Reaktionsgeschwindigkeit des Bots an der
    // Anzahl laufender Automatisierungs-Timer (900 Timer = 900 Entscheidungs-
    // gelegenheiten pro 10 s, ein Timer = eine) und dieselbe Ökonomie spielt
    // sich je nach Timer-Implementierung verschieden - siehe Stage-20/23-
    // Diagnose. Der Takt macht das Ergebnis von diesem Detail unabhängig.
    double lastDecisionMs = double.negativeInfinity;
    // Endlosschleifen-Schutz über die virtuelle Zeit statt über eine absolute
    // Ereignis-Zahl: Automatisierungs-Ticks sind legitime Ereignisse ohne
    // "Fortschritt" und erschöpften vorher das Budget (200.000 Ereignisse
    // waren bei ~130 Timern pro Stage nach ~32 virtuellen Minuten weg,
    // Stage 24 brauchte für die Mitglieder-Verdopplung aber ~37). Ein echter
    // Hänger zeigt sich dagegen daran, dass die virtuelle Uhr stehen bleibt.
    int eventsAtCurrentTime = 0;
    while (true) {
      final member = Game.ressources["Member"]?.value ?? 0;
      // Die letzte Stage endet nicht über die Mitgliederschwelle (Cap ==
      // Schwelle, "größer" ist unerreichbar), sondern über GameWonModifier.
      if (member > memberThreshold || game.hasCompletedGame) {
        return SimStageResult(
          reachedGoal: true,
          durationMs: nowMs,
          clicks: clicks,
          finalMember: member,
        );
      }

      if (nowMs - lastDecisionMs >= decisionIntervalMs || _events.isEmpty) {
        decide(this);
        lastDecisionMs = nowMs;
      }

      if (_events.isEmpty) {
        deadlock = true;
        deadlockReason = "Keine offenen Ereignisse und keine startbare Aufgabe mehr - "
            "echter Stillstand bei ${_resSnapshot()}";
        break;
      }

      final ev = _events.removeFirst();
      if (ev.dueMs > nowMs) {
        eventsAtCurrentTime = 0;
      } else if (++eventsAtCurrentTime > maxEventsWithoutTimeAdvance) {
        deadlock = true;
        deadlockReason = "Endlosschleife: $maxEventsWithoutTimeAdvance Ereignisse ohne "
            "Fortschritt der virtuellen Zeit bei t=${nowMs.toStringAsFixed(0)}ms - ${_resSnapshot()}";
        break;
      }
      nowMs = ev.dueMs;
      if (verbose && steps < 150) {
        // ignore: avoid_print
        print("[$steps] t=${nowMs.toStringAsFixed(0)} running=$runningTaskNames "
            "active=${Game.tasks.map((t) => t.name).toList()} events=${_events.length} "
            "${_resSnapshot()}");
      }
      ev.run();

      steps++;
      if (nowMs - stageStartMs > hardCapMs) {
        deadlock = true;
        deadlockReason = "hardCapMs (${(hardCapMs / 3600000).toStringAsFixed(1)}h virtuelle Zeit) "
            "überschritten ohne Zielerreichung.";
        break;
      }
    }

    return SimStageResult(
      reachedGoal: false,
      durationMs: nowMs,
      clicks: clicks,
      finalMember: Game.ressources["Member"]?.value ?? 0,
      deadlockReason: deadlockReason,
    );
  }

  String _resSnapshot() {
    return Game.ressources.entries
        .where((e) => ["Time", "Faith", "Money", "Member", "Wisdom"].contains(e.key))
        .map((e) => e.key == "Member"
            ? "Member: ${e.value.value.toStringAsFixed(1)}/${e.value.max.toStringAsFixed(0)}"
            : "${e.key}: ${e.value.value.toStringAsFixed(1)}")
        .join(" | ");
  }
}

class _SimEvent {
  final double dueMs;
  final int seq;
  final void Function() run;
  _SimEvent(this.dueMs, this.seq, this.run);
}

class SimStageResult {
  final bool reachedGoal;
  final double durationMs;
  final int clicks;
  final double finalMember;
  final String? deadlockReason;

  SimStageResult({
    required this.reachedGoal,
    required this.durationMs,
    required this.clicks,
    required this.finalMember,
    this.deadlockReason,
  });

  @override
  String toString() {
    final min = (durationMs / 60000).toStringAsFixed(1);
    return reachedGoal
        ? "OK: ${clicks} Klicks, ${min} virt. Min, Member=${finalMember.toStringAsFixed(1)}"
        : "DEADLOCK nach ${clicks} Klicks / ${min} virt. Min: $deadlockReason";
  }
}
