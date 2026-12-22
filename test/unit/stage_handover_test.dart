import 'package:flutter_test/flutter_test.dart';
import 'package:save_the_world_flutter_app/models/faith.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/game.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/subtractres.model.dart';
import 'package:save_the_world_flutter_app/models/member.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/task.model.dart';
import 'package:save_the_world_flutter_app/models/task_activation.modifier.dart';
import 'package:save_the_world_flutter_app/stages.dart';

/// Mechaniken, auf denen Wachstumsaufgaben und Versuchungen aufbauen:
/// Sperren von Aufgaben und prozentuale Abzüge.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Game game;

  setUp(() {
    Game.mInstance = null;
    game = Game.getInstance();
    game.isLoading = true; // Blockiert automatische Datei-Operationen
    Game.tasks.clear();
    game.resetAllAutomations();
    game.initRes();
  });

  group('Aufgaben sperren und entsperren', () {
    test('wirkt nach dem Laden auch auf die sichtbare Kopie', () {
      // Nach loadState() sind die Einträge in tasks und allTasks getrennte
      // Objekte - nur allTasks zu ändern bliebe auf dem Bildschirm unsichtbar.
      final visible = Task(name: "Wachstum");
      final definition = Task(name: "Wachstum");
      game.addTask(visible);
      game.allTasks = [definition];

      DisableTaskModifier(taskName: "Wachstum").modify();
      expect([visible.enabled, definition.enabled], [false, false]);

      EnableTaskModifier(taskName: "Wachstum").modify();
      expect([visible.enabled, definition.enabled], [true, true]);
    });

    test('ein neues Spiel startet ohne geerbte Sperren', () {
      final task = allStages[18].allTasks.last..enabled = false;
      game.resetAllAutomations();
      expect(task.enabled, isTrue);
    });
  });

  group('Prozentualer Abzug', () {
    SubtractRes tenPercentFaith() => SubtractRes(ressources: [
          Faith(value: 1.0, multiplierResourceName: "Faith", multiplierValue: 0.1),
        ]);

    test('zieht den Anteil des aktuellen Bestands ab', () {
      Game.ressources[Faith().name]!.setValue(1000.0);
      tenPercentFaith().modify();
      expect(Game.ressources[Faith().name]!.value, closeTo(900.0, 0.001));
    });

    test('wird bei negativem Glauben nicht zur Gutschrift', () {
      Game.ressources[Faith().name]!.setValue(-1000.0);
      tenPercentFaith().modify();
      expect(Game.ressources[Faith().name]!.value, -1000.0);
    });

    test('der eigene Mitglieder-Anteil bleibt davon unberührt', () {
      Game.ressources[Member().name]!.max = 1e9;
      Game.ressources[Member().name]!.setValue(1000.0);
      SubtractRes(ressources: [
        Member(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.05),
      ]).modify();
      expect(Game.ressources[Member().name]!.value, closeTo(950.0, 0.001));
    });
  });
}
