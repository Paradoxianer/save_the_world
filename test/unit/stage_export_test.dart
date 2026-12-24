import 'package:flutter_test/flutter_test.dart';
import 'package:save_the_world_flutter_app/data/stages/common_tasks.dart';
import 'package:save_the_world_flutter_app/editor/utils/stage_export_utils.dart';
import 'package:save_the_world_flutter_app/models/game.ressource.model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('der Export schreibt die Definition, nicht den gerade ausgerechneten Ertrag', () {
    Game.mInstance = null;
    final game = Game.getInstance()..isLoading = true;
    game.initRes();
    Game.ressources["Member"]!.setValue(1000.0);

    final code = StageExportUtils.exportLibrary([basePrayer]);

    expect(code, contains('Faith(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.03, base: 15.0)'));
  });
}
