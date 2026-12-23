import 'package:save_the_world_flutter_app/models/task.model.dart';

class Stage {
  final int level;
  final int member;
  final String description;
  final List<String> activeTasks;
  final List<String> randomTasks;
  final List<Task> allTasks;

  /// Aufgaben früherer Stages, die beim Betreten dieser Stage an andere
  /// übergeben werden und aus der Liste verschwinden (siehe
  /// Game.handOverTasks()). Wichtig für die Wachstumsaufgaben: Ihr Ertrag
  /// skaliert mit der Mitgliederzahl - blieben alte stehen, würden sie sich
  /// Stage für Stage aufaddieren.
  final List<String> handedOverTasks;

  /// Wechsel in eine neue Größenordnung: Beim Betreten dieser Stage gehen alle
  /// Aufgaben in den Ruhestand, die es seit der Stage [retiresTasksBefore]
  /// nicht mehr gibt - außer den Kernaufgaben (coreTaskNames) und noch nicht
  /// gebauten Generatoren (Task.isUnusedGenerator). So bleiben die
  /// aktuelle und die vorige Größenordnung spielbar, statt dass sich bis zum
  /// Ende 90 Aufgaben ansammeln. Bereits laufende Automatisierungen laufen
  /// weiter (siehe Game.automations): Die Arbeit übernehmen jetzt andere.
  final int? retiresTasksBefore;

  /// Erklärt im Dialog zum Stufenaufstieg, wer die Aufgaben jetzt übernimmt.
  final String? retirementMessage;

  Stage({
    required this.level,
    this.member = 0,
    this.description = "",
    this.activeTasks = const [],
    this.randomTasks = const [],
    this.allTasks = const [],
    this.handedOverTasks = const [],
    this.retiresTasksBefore,
    this.retirementMessage,
  });
}
