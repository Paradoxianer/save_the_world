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

  Stage({
    required this.level,
    this.member = 0,
    this.description = "",
    this.activeTasks = const [],
    this.randomTasks = const [],
    this.allTasks = const [],
    this.handedOverTasks = const [],
  });
}
