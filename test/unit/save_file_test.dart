import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:save_the_world_flutter_app/data_manager.dart';

import '../helpers/test_storage.dart';

/// Regression: Trafen zwei Speichervorgänge zusammen (Stufenaufstieg und
/// automatisches Speichern), schrieben beide gleichzeitig in dieselbe Datei.
/// Übrig blieb gemischter Text, an dem das Laden beim nächsten Start scheiterte.
void main() {
  final dir = useTempDocumentsDirectory();

  test('gleichzeitiges Speichern hinterlässt immer den vollständigen letzten Stand', () async {
    // Zwei Instanzen, wie sie nach einem Neustart des Spiels entstehen.
    final managers = [DataManager(), DataManager()];
    String state(int i) => json.encode({'nr': i, 'daten': 'x' * ((i % 7) * 40000)});

    for (int round = 0; round < 5; round++) {
      await Future.wait([for (int i = 0; i < 20; i++) managers[i % 2].writeJson('Game', state(i))]);
      expect(await managers.first.readData('Game'), state(19));
    }
    expect(dir.listSync().map((f) => f.uri.pathSegments.last), ['Game.json'], reason: 'keine Zwischendateien');
  });

  test('ein Leser sieht nie eine halb geschriebene Datei', () async {
    final manager = DataManager();
    final writes = [for (int i = 0; i < 40; i++) manager.writeJson('Game', json.encode({'daten': 'x' * 200000}))];
    for (int i = 0; i < 40; i++) {
      expect(() => json.decode(File('${dir.path}/Game.json').readAsStringSync()), returnsNormally);
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
    await Future.wait(writes);
  });
}
