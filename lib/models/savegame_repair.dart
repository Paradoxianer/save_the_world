import 'package:save_the_world_flutter_app/models/autoexecute.model.dart';
import 'package:save_the_world_flutter_app/models/modifier.model.dart';
import 'package:save_the_world_flutter_app/models/task.model.dart';

/// Repariert eine geladene Aufgabe, deren Wirkung im Spielstand fehlt.
///
/// Bis zu dieser Version kannte Modifier.fromJson() weder MultiplyRes noch
/// AddToRandom und ersetzte beide durch einen leeren Platzhalter. Beim
/// nächsten Speichern war die Wirkung dann auch in der Datei verloren. Die
/// Definition der Stage kennt sie noch - von dort wird sie zurückgeholt, der
/// Ausbaustand einer Automatisierung bleibt erhalten.
void repairLostEffects(Task task, Iterable<Task> definitions) {
  if (!task.myModifier.any(_isPlaceholder)) return;
  for (final definition in definitions) {
    if (definition.name != task.name || definition.myModifier.length != task.myModifier.length) continue;
    for (int i = 0; i < task.myModifier.length; i++) {
      final damaged = task.myModifier[i];
      if (!_isPlaceholder(damaged)) continue;
      final intact = definition.myModifier[i];
      task.myModifier[i] = intact is AutoExecuteModifier && damaged is AutoExecuteModifier
          ? AutoExecuteModifier(
              modifiers: intact.modifiers,
              intervalMs: intact.intervalMs,
              activationCount: damaged.activationCount,
            )
          : intact;
    }
    return;
  }
}

bool _isPlaceholder(Modifier modifier) =>
    modifier.runtimeType == Modifier || (modifier is AutoExecuteModifier && modifier.modifiers.any(_isPlaceholder));
