import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:save_the_world_flutter_app/data/stages/common_tasks.dart';
import 'package:save_the_world_flutter_app/models/addres.model.dart';
import 'package:save_the_world_flutter_app/models/autoexecute.model.dart';
import 'package:save_the_world_flutter_app/models/faith.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/game.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/money.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/removetask.model.dart';
import 'package:save_the_world_flutter_app/models/subtractres.model.dart';
import 'package:save_the_world_flutter_app/models/task.model.dart';
import 'package:save_the_world_flutter_app/stages.dart';

/// Beim Wechsel der Größenordnung gehen alte Aufgaben in den Ruhestand (siehe
/// Stage.retiresTasksBefore), damit die Liste überschaubar bleibt.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Game game;

  setUp(() {
    Game.mInstance = null;
    game = Game.getInstance();
    game.isLoading = true; // Blockiert automatische Datei-Operationen
    Game.tasks.clear();
    game.completedOnceTasks.clear();
    game.resetAllAutomations();
    game.initRes();
  });

  // Die Uhr eines alten Spiels läuft weiter - ohne das blendet sie im nächsten
  // Test mit etwas Glück ein Zufallsereignis ein.
  tearDown(() => game.randomTasks = []);

  Set<String> visible() => Game.tasks.map((t) => t.name).toSet();
  final tierChanges = [for (int s = 0; s < allStages.length; s++) if (allStages[s].retiresTasksBefore != null) s];

  test('jeder Wechsel behält die vorige Größenordnung und erklärt den Abschied', () {
    expect(tierChanges, isNotEmpty);
    for (int i = 0; i < allStages.length; i++) {
      final stage = allStages[i];
      expect(stage.retirementMessage != null, stage.retiresTasksBefore != null, reason: 'Stage $i');
    }
    for (int i = 1; i < tierChanges.length; i++) {
      expect(allStages[tierChanges[i]].retiresTasksBefore, tierChanges[i - 1], reason: 'Stage ${tierChanges[i]}');
    }
  });

  test('ältere Aufgaben gehen, Kernaufgaben bleiben bis zum Schluss', () {
    final seen = <String>{};
    for (int s = 0; s < allStages.length; s++) {
      game.initStage(s);
      for (final t in allStages[s].allTasks) {
        if (!visible().contains(t.name)) game.addTask(t);
      }
      seen.addAll(visible());
      expect(visible(), containsAll(seen.intersection(coreTaskNames)), reason: 'Stage $s');

      final cutOff = allStages[s].retiresTasksBefore;
      if (cutOff == null) continue;
      final current = {for (final stage in allStages.sublist(cutOff, s + 1)) ...stage.allTasks.map((t) => t.name)};
      final leftOvers = Game.tasks.where((t) => !current.contains(t.name) && !coreTaskNames.contains(t.name));
      expect(leftOvers.where((t) => !t.isUnusedGenerator).map((t) => t.name), isEmpty, reason: 'Stage $s');
    }
    expect(seen, containsAll(coreTaskNames), reason: 'Kernaufgabe umbenannt?');
  });

  test('ein ungebauter Generator bleibt stehen, ein wiederholbarer nicht', () {
    Task generator(String name, {required bool removesItself}) => Task(name: name, modifier: [
          AutoExecuteModifier(intervalMs: 1000, modifiers: [AddRes(ressources: [Money(value: 1.0)])]),
          if (removesItself) RemoveTask(task: name),
        ]);
    game.addTask(generator("Akademie", removesItself: true));
    game.addTask(generator("Sitzung", removesItself: false));

    game.handOverTasks(tierChanges.first);

    expect(visible(), {"Akademie"});
  });

  // Bilder von Hand weiterdrehen: testWidgets verlangt, dass am Ende alle
  // Uhren stehen - die des Spiels läuft aber immer.
  Duration now = Duration.zero;
  Future<void> frame(Duration elapsed) async {
    now += elapsed;
    SchedulerBinding.instance.handleBeginFrame(now);
    SchedulerBinding.instance.handleDrawFrame();
    await Future<void>.delayed(Duration.zero); // whenComplete-Rückrufe
  }

  test('eine abgegebene oder entfernte Krise bestraft den Spieler nicht mehr', () async {
    Game.ressources[Faith().name]!.setValue(100.0);
    Task crisis(String name) =>
        Task(name: name, timeToSolve: 5000.0, missed: [SubtractRes(ressources: [Faith(value: 10.0)])]);

    game.addTask(crisis("Alter Streit"));
    game.handOverTasks(tierChanges.first);
    game.addTask(crisis("Gelöster Streit"));
    RemoveTask(task: "Gelöster Streit").modify();
    game.addTask(crisis("Neuer Streit")); // Gegenprobe: diese Frist läuft ab
    await frame(const Duration(seconds: 1));
    await frame(const Duration(seconds: 6));

    expect(visible(), {"Neuer Streit"});
    expect(Game.ressources[Faith().name]!.value, 90.0);
  });

  test('eine laufende Aufgabe zahlt ihren Ertrag trotz Abgabe noch aus', () async {
    Game.ressources[Money().name]!.setValue(0.0);
    final task = Task(name: "Alte Arbeit", duration: 5000.0, award: [Money(value: 7.0)]);
    game.addTask(task);
    task.start();
    game.handOverTasks(tierChanges.first);
    await frame(const Duration(seconds: 1));
    await frame(const Duration(seconds: 6));

    expect(visible(), isEmpty);
    expect(Game.ressources[Money().name]!.value, 7.0);
  });

  test('mit der neuen Stage gilt ihre Fassung: Beten kostet keinen Glauben mehr', () {
    game.addTask(allStages[1].allTasks.firstWhere((t) => t.name == "Beten"));
    expect(Game.tasks.single.cost.map((c) => c.name), contains(Faith().name), reason: 'Ausgangslage geändert?');

    game.handOverTasks(2);

    expect(Game.tasks.single.cost.map((c) => c.name), isNot(contains(Faith().name)));
    expect(Game.tasks.single.award.map((a) => a.name), contains(Faith().name));
  });

  test('eine laufende Aufgabe macht in der neuen Fassung an gleicher Stelle weiter', () async {
    Game.ressources[Money().name]!.setValue(0.0);
    final before = Task(name: "Arbeit", duration: 10000.0, award: [Money(value: 1.0)]);
    final after = Task(name: "Arbeit", duration: 10000.0, award: [Money(value: 7.0)]);
    before.start();
    await frame(const Duration(seconds: 1));
    await frame(const Duration(seconds: 6));

    after.takeOver(before);
    expect(after.controller.value, closeTo(0.6, 0.01));
    await frame(const Duration(seconds: 1));
    await frame(const Duration(seconds: 5));

    expect(Game.ressources[Money().name]!.value, 7.0, reason: 'genau einmal, nach der neuen Fassung');
  });
}
