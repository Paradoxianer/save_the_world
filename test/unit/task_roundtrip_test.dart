import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:save_the_world_flutter_app/models/autoexecute.model.dart';
import 'package:save_the_world_flutter_app/models/modifier.model.dart';
import 'package:save_the_world_flutter_app/models/money.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/savegame_rules.dart';
import 'package:save_the_world_flutter_app/models/task.model.dart';
import 'package:save_the_world_flutter_app/stages.dart';

/// Beim Laden entsteht jede Aufgabe neu aus JSON. Ein Modifier, den
/// Modifier.fromJson() nicht kennt, wurde dabei stillschweigend zu einem
/// wirkungslosen Platzhalter - so verlor MultiplyRes nach jedem Neustart der
/// App seine Wirkung, und mit ihm fast jede Automatisierung.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  List<Type> effects(List<Modifier> modifiers) => [
        for (final m in modifiers) ...[
          m.runtimeType,
          if (m is AutoExecuteModifier) ...effects(m.modifiers),
        ],
      ];

  for (final stage in allStages) {
    test('Stage ${stage.level}: jede Aufgabe übersteht Speichern und Laden', () {
      for (final task in stage.allTasks) {
        final saved = json.encode(task.toJson());
        final loaded = Task.fromJson(json.decode(saved) as Map<String, dynamic>);

        // Unendlich wird beim Laden bewusst auf +-1e15 begrenzt.
        final expected = saved.replaceAll(RegExp(r'\\*"-Infinity\\*"'), '-1000000000000000.0');
        expect(json.encode(loaded.toJson()), expected, reason: task.name);
        for (final (before, after) in [
          (task.myModifier, loaded.myModifier),
          (task.missed, loaded.missed),
          (task.online, loaded.online),
        ]) {
          expect(effects(after), effects(before), reason: task.name);
        }
      }
    });
  }

  group('Spielstand und aktuelle Regeln', () {
    final sitting = allStages[16].allTasks.firstWhere((t) => t.name == "Strategische Sitzung einberufen");
    Map<String, dynamic> save(Task task) => json.decode(json.encode(task.toJson())) as Map<String, dynamic>;

    test('ein laufendes Spiel bekommt neue Preise und behält seinen Fortschritt', () {
      final old = save(sitting)
        ..['cost'] = json.encode([Money(value: 1.0)])
        ..['duration'] = 1.0
        ..['enabled'] = false;

      final loaded = restoreTask(old, allStages);

      expect(json.encode(loaded.cost), json.encode(sitting.cost));
      expect(loaded.duration, sitting.duration);
      expect(loaded.enabled, isFalse);
    });

    test('ein beschädigter Spielstand bekommt die Wirkung zurück, der Ausbaustand bleibt', () {
      final damaged = save(sitting)
        ..['modifier'] = json.encode([
          {
            'name': 'AutoExecuteModifier',
            'modifiers': [
              {'name': 'MultiplyRes'},
            ],
            'intervalMs': 10000,
            'activationCount': 7,
          },
        ]);

      final loaded = restoreTask(damaged, allStages);

      expect(effects(loaded.myModifier), effects(sitting.myModifier));
      expect(loaded.myModifier.whereType<AutoExecuteModifier>().single.activationCount, 7);
    });

    test('bei mehrfach vergebenen Namen gilt die jüngste erreichte Fassung', () {
      const name = "Finanzprüfung (Krise)"; // Stage 14 und 24
      Task definition(int s) => allStages[s].allTasks.firstWhere((t) => t.name == name);
      final saved = save(definition(14));

      List<double> prices(Task task) => [for (final c in task.cost) c.value];
      expect(prices(restoreTask(saved, allStages.take(20))), prices(definition(14)));
      expect(prices(restoreTask(saved, allStages)), prices(definition(24)));
    });

    test('eine unbekannte Aufgabe bleibt, wie sie gespeichert wurde', () {
      final loaded = restoreTask(save(Task(name: "Früher einmal", cost: [Money(value: 3.0)])), allStages);
      expect(loaded.cost.single.value, 3.0);
    });

    test('die Restfrist einer Krise läuft nach dem Laden nicht schneller ab', () {
      final crisis = Task(name: "Früher einmal", duration: 10000.0, timeToSolve: 90000.0);
      final saved = save(crisis)..['controllerStatus'] = json.encode("AnimationStatus.reverse");
      final loaded = Task.fromJson(saved);
      expect(loaded.controller.duration, const Duration(seconds: 90));
      loaded.stop();
    });
  });
}
