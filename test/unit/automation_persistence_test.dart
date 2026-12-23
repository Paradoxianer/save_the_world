import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:save_the_world_flutter_app/models/autoexecute.model.dart';
import 'package:save_the_world_flutter_app/models/game.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/task.model.dart';
import 'package:save_the_world_flutter_app/stages.dart';

/// Regression: Nach einem Neustart der App standen alle Automatisierungen
/// still, weil sie nur am Button hingen und der oft schon verschwunden war.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Entfernt sich nach dem Einstellen selbst, die Automatisierung läuft weiter.
  const hidden = "Generalsekretär berufen";

  Game freshGame() {
    Game.mInstance = null;
    final game = Game.getInstance();
    game.isLoading = true;
    Game.tasks.clear();
    game.completedOnceTasks.clear();
    game.resetAllAutomations();
    game.initRes();
    return game;
  }

  /// Speichert den Spielstand und lädt ihn in einen neuen App-Prozess, in dem
  /// auch die statischen Stage-Objekte wieder unberührt sind.
  Game restart(Game game, {Map<String, dynamic> Function(Map<String, dynamic>)? edit}) {
    final saved = json.decode(json.encode(game.toJson())) as Map<String, dynamic>;
    game.resetAllAutomations();
    final next = freshGame();
    next.loadGame(json.encode(edit == null ? saved : edit(saved)));
    return next;
  }

  Task definition(String name) => allStages.expand((s) => s.allTasks).firstWhere((t) => t.name == name);

  test('läuft nach dem Neustart weiter, auch wenn der Button längst weg ist', () {
    final game = freshGame();
    definition(hidden).modify();
    expect(Game.tasks.any((t) => t.name == hidden), isFalse);

    final next = restart(game);
    expect(next.automations[hidden]?.activationCount, 1);
    next.resetAllAutomations();
  });

  test('der Ausbaustand bleibt erhalten und wächst auf einem einzigen Timer weiter', () {
    const repeatable = "Strategische Sitzung einberufen";
    final game = freshGame();
    for (int i = 0; i < 3; i++) {
      definition(repeatable).modify();
    }

    final next = restart(game);
    expect(next.automations[repeatable]?.activationCount, 3);

    // Die geladene Aufgabe ist eine andere Instanz als die laufende.
    final loadedCopy = Task.fromJson(definition(repeatable).toJson());
    final before = definition(repeatable).myModifier.whereType<AutoExecuteModifier>().single;
    loadedCopy.myModifier.whereType<AutoExecuteModifier>().single.activationCount = 0;
    loadedCopy.modify();
    expect(next.automations[repeatable]?.activationCount, 4);
    expect(before.activationCount, 0, reason: "der alte Timer muss abgelöst sein");
    next.resetAllAutomations();
  });

  test('alte Spielstände ohne Verzeichnis bekommen erledigte Einmal-Generatoren zurück', () {
    const milestone = "Internationales Medienhaus gründen";
    final game = freshGame();
    game.markOnceCompleted(milestone);

    final next = restart(game, edit: (saved) => saved..remove('automations'));
    expect(next.automations[milestone]?.activationCount, 1);
    next.resetAllAutomations();
  });

  test('ein neues Spiel hält alles an', () {
    final game = freshGame();
    definition(hidden).modify();
    game.resetAllAutomations();
    expect(game.automations, isEmpty);
    expect(definition(hidden).myModifier.whereType<AutoExecuteModifier>().single.activationCount, 0);
  });
}
