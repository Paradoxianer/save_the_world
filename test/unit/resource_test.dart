import 'package:flutter_test/flutter_test.dart';
import 'package:save_the_world_flutter_app/models/faith.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/game.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/money.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/member.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/ressource.model.dart';

void main() {
  // Required for Ticker initialization in Game model
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Ressource Model Tests', () {
    test('Standard values and constraints', () {
      final res = Ressource(name: "Test", value: 50.0, min: 0.0, max: 100.0);
      
      expect(res.value, 50.0);
      
      res.add(Ressource(name: "Test", value: 60.0));
      expect(res.value, 100.0, reason: "Should cap at max");
      
      res.subtract(Ressource(name: "Test", value: 110.0));
      expect(res.value, 0.0, reason: "Should cap at min");
    });

    test('Dynamic Multiplier Calculation (Smart Awards)', () {
      // Setup global resources for multiplier lookup
      Game.mInstance = null; // Reset singleton
      final game = Game.getInstance();
      game.isLoading = false;

      Game.ressources["Member"] = Member(value: 10.0);
      
      final dynamicAward = Money(
        value: 2.0, 
        multiplierResourceName: "Member", 
        multiplierValue: 1.5
      );

      // Formula: base (2.0) * Member (10.0) * factor (1.5) = 30.0
      expect(dynamicAward.value, 30.0);
      
      // Change dependency
      Game.ressources["Member"]?.value = 20.0;
      expect(dynamicAward.value, 60.0, reason: "Award should react to dependency change");
    });

    test('ein Grundbetrag kommt zum mitwachsenden Anteil dazu und übersteht das Speichern', () {
      Game.mInstance = null;
      Game.getInstance().isLoading = true;
      Game.ressources["Member"] = Member(value: 100.0);
      final award = Faith(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.1, base: 15.0);

      expect(award.value, 25.0);
      expect(Ressource.fromJson(award.toJson()).value, 25.0);
    });
  });
}
