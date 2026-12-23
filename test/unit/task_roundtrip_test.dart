import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:save_the_world_flutter_app/models/autoexecute.model.dart';
import 'package:save_the_world_flutter_app/models/modifier.model.dart';
import 'package:save_the_world_flutter_app/models/savegame_repair.dart';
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

  test('ein bereits beschädigter Spielstand bekommt die Wirkung aus der Stage zurück', () {
    final definitions = allStages.expand((s) => s.allTasks);
    final sitting = definitions.firstWhere((t) => t.name == "Strategische Sitzung einberufen");
    final damaged = json.decode(json.encode(sitting.toJson())) as Map<String, dynamic>;
    damaged['modifier'] = json.encode([
      {
        'name': 'AutoExecuteModifier',
        'modifiers': [
          {'name': 'MultiplyRes'},
        ],
        'intervalMs': 10000,
        'activationCount': 7,
      },
    ]);

    final loaded = Task.fromJson(damaged);
    repairLostEffects(loaded, definitions);

    expect(effects(loaded.myModifier), effects(sitting.myModifier));
    expect(loaded.myModifier.whereType<AutoExecuteModifier>().single.activationCount, 7);
  });
}
