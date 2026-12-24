import 'dart:math';

import 'package:save_the_world_flutter_app/globals.dart';
import 'package:save_the_world_flutter_app/models/game.ressource.model.dart';
import 'package:save_the_world_flutter_app/stages.dart';

import 'game_simulator.dart';
import 'sim_policies.dart';

/// Ergebnis einer einzelnen Stage innerhalb eines durchgängigen Laufs -
/// Zeit/Klicks als DELTA seit Betreten der Stage, nicht kumulativ.
class StageDelta {
  final bool reachedGoal;
  final double durationMs;
  final int clicks;
  final double finalMember;

  /// Wann der Meilenstein geschafft war, als Anteil der Stage-Dauer. 1.0 heißt:
  /// Die Gemeinde stieß vorher ans Limit und musste warten.
  final double? milestoneShare;

  /// Länge der Aufgabenliste am Ende der Stage.
  final int visibleTasks;
  final String? deadlockReason;

  StageDelta({
    required this.reachedGoal,
    required this.durationMs,
    required this.clicks,
    required this.finalMember,
    this.milestoneShare,
    required this.visibleTasks,
    this.deadlockReason,
  });

  @override
  String toString() {
    final min = (durationMs / 60000).toStringAsFixed(1);
    return reachedGoal
        ? "OK: $clicks Klicks, $min virt. Min, Member=${finalMember.toStringAsFixed(1)}"
        : "DEADLOCK nach $clicks Klicks / $min virt. Min: $deadlockReason";
  }
}

/// Spielt einen kompletten, zusammenhängenden Durchlauf von Stage 0 bis zur
/// letzten Stage (oder bis zum ersten echten Deadlock) und gibt die
/// Pro-Stage-Deltas zurück. Bricht bei einem Deadlock ab, weil eine spätere
/// Stage ohne den Fortschritt der vorherigen ohnehin nicht aussagekräftig
/// getestet werden kann. [temptations] bestimmt, ob der Bot den Versuchungen
/// in Stage 18/19/21 widersteht oder ihnen nachgibt. [relaxed] spielt gemütlich
/// (siehe RelaxedPolicy).
List<StageDelta> runContinuousPlaythrough({
  required bool includeRandomEvents,
  required Random? random,
  TemptationStyle temptations = TemptationStyle.resist,
  bool relaxed = false,
}) {
  Game.mInstance = null;
  final game = Game.getInstance();
  game.isLoading = true;
  Game.tasks.clear();
  game.completedOnceTasks.clear();
  // allStages-Objekte sind statische Singletons (siehe initStage()) und
  // werden vom Normal- UND vom Optimal-Lauf geteilt - ohne Reset erbte der
  // zweite Lauf den Ausbaustand (AutoExecuteModifier.activationCount) des
  // ersten.
  game.resetAllAutomations();
  game.initRes(); // echter Spielstart: Faith 100, Money 20, Time 24, Member 2, Wisdom 10, Member.max 20

  final sim = GameSimulator(game, random: random);
  final decide = relaxed
      ? RelaxedPolicy().call
      : SmartPolicy(handleCrises: includeRandomEvents, temptations: temptations).call;
  final thresholds = levels.keys.toList();

  final results = <StageDelta>[];
  double prevMs = 0;
  int prevClicks = 0;

  for (int stageIndex = 0; stageIndex < allStages.length; stageIndex++) {
    final stage = allStages[stageIndex];
    sim.resetStats();
    game.allTasks = stage.allTasks;

    final result = sim.runStage(
      stageIndex: stageIndex,
      activeTaskNames: stage.activeTasks,
      randomTaskNames: stage.randomTasks,
      memberThreshold: thresholds[stageIndex].toDouble(),
      decide: decide,
      includeRandomEvents: includeRandomEvents,
    );

    results.add(StageDelta(
      reachedGoal: result.reachedGoal,
      durationMs: result.durationMs - prevMs,
      clicks: result.clicks - prevClicks,
      finalMember: result.finalMember,
      milestoneShare:
          sim.milestoneAtMs == null ? null : (sim.milestoneAtMs! - prevMs) / (result.durationMs - prevMs),
      visibleTasks: Game.tasks.length,
      deadlockReason: result.deadlockReason,
    ));
    prevMs = result.durationMs;
    prevClicks = result.clicks;

    if (!result.reachedGoal) break; // spätere Stages ohne diesen Fortschritt nicht aussagekräftig
  }

  return results;
}
