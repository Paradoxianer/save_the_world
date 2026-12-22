import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:save_the_world_flutter_app/globals.dart';
import 'package:save_the_world_flutter_app/models/autoexecute.model.dart';
import 'package:save_the_world_flutter_app/models/game.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/member.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/task.model.dart';
import 'package:save_the_world_flutter_app/models/task_activation.modifier.dart';
import 'package:save_the_world_flutter_app/stages.dart';

import 'sim/playthrough.dart';
import 'sim/sim_policies.dart';

/// Ab dieser Stage trägt eine eigene Aufgabe das Wachstum.
const int _firstGrowthStage = 8;

/// Stage 31 teilt ihr Wachstum bewusst auf zwei Aufgaben auf (Feindesliebe
/// und Nächstenliebe), jede mit dem halben Ertrag.
const Map<int, int> _carriersPerStage = {31: 2};

bool _isTemptation(Task t) => t.myModifier.any((m) => m is DisableTaskModifier);

/// Wachstumsaufgabe: der Mitglieder-Ertrag wächst mit der Mitgliederzahl.
bool _isGrowthCarrier(Task t) =>
    !_isTemptation(t) && t.award.any((a) => a.name == Member().name && a.multiplierResourceName == Member().name);

void _applyModifiers(Task t) {
  for (final m in t.myModifier) {
    if (m is! AutoExecuteModifier) m.modify();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Game game;

  setUp(() {
    Game.mInstance = null;
    game = Game.getInstance();
    game.isLoading = true;
    Game.tasks.clear();
    game.completedOnceTasks.clear();
    game.resetAllAutomations();
    game.initRes();
  });

  group('Wachstum gehört zur Stage', () {
    test('jede Stage hat ihre eigene Wachstumsaufgabe, nie laufen alte mit', () {
      for (int s = 0; s < allStages.length; s++) {
        game.initStage(s);
        // Alles abschließen, was in dieser Stage sichtbar wird - ohne
        // Versuchungen, deren Folgekrise die Wachstumsaufgabe sperrt.
        final done = <String>{};
        for (var next = _nextOpen(done); next != null; next = _nextOpen(done)) {
          done.add(next.name);
          _applyModifiers(next);
        }

        final carriers = Game.tasks.where(_isGrowthCarrier).map((t) => t.name).toList();
        final isLast = s == allStages.length - 1;
        final expected = s < _firstGrowthStage || isLast ? 0 : (_carriersPerStage[s] ?? 1);
        expect(carriers, hasLength(expected), reason: "Stage $s: $carriers");
        if (expected > 0) {
          final own = allStages[s].allTasks.map((t) => t.name);
          expect(carriers, everyElement(isIn(own)), reason: "Stage $s trägt noch altes Wachstum");
        }
      }
    });

    test('ein Spielstand von vor Stage 29 rückt beim nächsten Wachstum nach', () {
      // Alte Zählung: Stage 29 = 640 Mio. bis 1,28 Mrd. - heute Stage 30.
      final member = Game.ressources[Member().name]!..max = 1280000000.0;
      game.stage = 29;
      member.setValue(700000000.0);
      game.isLoading = false;
      member.add(Member(value: 1.0));
      game.isLoading = true;

      expect(game.stage, 30);
      expect(member.max, levels.keys.elementAt(30));
    });
  });

  group('Versuchungen: schnell oder gesund', () {
    const temptations = {
      18: "Großprojekt Wasserversorgung",
      19: "Weltweite Kampagne ausstrahlen",
      21: "Weltweiten Friedensgipfel ausrichten",
    };

    temptations.forEach((s, name) {
      test('Stage $s: "$name" sperrt das gesunde Wachstum bis zur Folgekrise', () {
        game.allTasks = allStages[s].allTasks;
        final healthy = game.allTasks.singleWhere(_isGrowthCarrier);
        final temptation = game.getTask(name)!;
        game.addTask(healthy);
        game.addTask(temptation);

        _applyModifiers(temptation);
        expect(healthy.enabled, isFalse);
        expect(Game.tasks, isNot(contains(temptation)), reason: "darf nicht sofort wiederholbar sein");
        final crisis = Game.tasks.singleWhere((t) => t.timeToSolve != double.infinity);

        final member = Game.ressources[Member().name]!..max = 1e9;
        member.setValue(1000000.0);
        final gain = temptation.award.singleWhere((a) => a.name == Member().name).value;
        crisis.miss();
        expect(member.value, closeTo(1000000.0 - gain, 1.0), reason: "wer nichts tut, verliert den Zulauf wieder");
        expect(healthy.enabled, isTrue);
        expect(Game.tasks, isNot(contains(crisis)));
      });
    });

    test('nachgeben und aufarbeiten ist schneller, kostet aber Glauben - ignorieren ist am langsamsten', () {
      double minutes(TemptationStyle style) {
        final run = runContinuousPlaythrough(includeRandomEvents: true, random: Random(42), temptations: style);
        expect(run.where((r) => r.reachedGoal), hasLength(allStages.length), reason: "$style muss durchspielbar sein");
        return temptations.keys.fold(0.0, (sum, s) => sum + run[s].durationMs / 60000);
      }

      final healthy = minutes(TemptationStyle.resist);
      expect(minutes(TemptationStyle.giveInAndRepair), lessThan(healthy));
      expect(minutes(TemptationStyle.giveInAndIgnore), greaterThan(healthy));
    });
  });
}

/// Nächste sichtbare Aufgabe, die noch nicht abgeschlossen wurde.
Task? _nextOpen(Set<String> done) {
  for (final t in Game.tasks) {
    if (!done.contains(t.name) && !_isTemptation(t)) return t;
  }
  return null;
}
