import 'package:save_the_world_flutter_app/models/autoexecute.model.dart';
import 'package:save_the_world_flutter_app/models/stage.model.dart';
import 'package:save_the_world_flutter_app/models/task.model.dart';

/// Was an einer Aufgabe zum Spielstand gehört. Alles andere (Preise, Erträge,
/// Dauer, Wirkung) sind Regeln und kommen immer aus der Stage-Definition.
const List<String> _stateKeys = ['controllerStatus', 'controllerValue', 'enabled'];

/// Stellt eine gespeicherte Aufgabe mit den aktuellen Regeln wieder her.
///
/// Der Spielstand enthält jede Aufgabe vollständig. Würden wir ihn wörtlich
/// übernehmen, behielte ein laufendes Spiel nach einem Update für immer die
/// alten Preise - und Wirkungen, die ältere Versionen beim Speichern verloren
/// haben (MultiplyRes, AddToRandom), blieben verschwunden.
///
/// [stages] sind die bisher erreichten Stages. Gibt es einen Namen mehrfach,
/// gilt die jüngste Fassung. Aufgaben, die keine Stage mehr kennt, bleiben,
/// wie sie gespeichert wurden.
Task restoreTask(Map<String, dynamic> saved, Iterable<Stage> stages) {
  final definitions = stages.expand((s) => s.allTasks).where((t) => t.name == saved['name']);
  if (definitions.isEmpty) return Task.fromJson(saved);

  final task = Task.fromJson({
    ...definitions.last.toJson(),
    for (final key in _stateKeys)
      if (saved.containsKey(key)) key: saved[key],
  });
  final savedLevel = _automationLevel(saved);
  for (final automation in task.myModifier.whereType<AutoExecuteModifier>()) {
    automation.activationCount = savedLevel;
  }
  return task;
}

/// Ausbaustand der Automatisierung im Spielstand (höchstens eine je Aufgabe).
int _automationLevel(Map<String, dynamic> saved) => Task.modifiersFromJson(saved['modifier'])
    .whereType<AutoExecuteModifier>()
    .fold(0, (sum, automation) => sum + automation.activationCount);
