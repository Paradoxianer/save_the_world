import 'package:save_the_world_flutter_app/models/addtask.model.dart';
import 'package:save_the_world_flutter_app/models/faith.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/member.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/message.modifier.dart';
import 'package:save_the_world_flutter_app/models/money.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/publicity.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/removetask.model.dart';
import 'package:save_the_world_flutter_app/models/stage.model.dart';
import 'package:save_the_world_flutter_app/models/setmax.model.dart';
import 'package:save_the_world_flutter_app/models/subtractres.model.dart';
import 'package:save_the_world_flutter_app/models/task.model.dart';
import 'package:save_the_world_flutter_app/models/time.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/wisdome.ressource.model.dart';
import 'package:save_the_world_flutter_app/data/stages/common_tasks.dart';

final Stage stage13 = Stage(
  level: 13,
  member: 20000,
  description: "Beeinflussende Kirche Level 3 - DNA-Transfer und internationale Identität.",
  activeTasks: [
    "Bibellesen", "Beten", 
    "Schlafen", 
    "Kollekte", 
    "DNA-Transfer Workshop", 
    "Drehbuch schreiben",
    "Tochtergemeinden gründen und Älteste einsetzen",
  ],
  randomTasks: ["Theologische Grundsatzfrage (Krise)", "Der Heilige Geist möchte wirken"],
  handedOverTasks: [
    "Regionalleiter einsetzen",
  ],
  allTasks: [
    ...fsjQuestline,
    baseBible,
    basePrayer,
    baseSleep,
    collectMoney,
    holySpiritWorking,
    Task(
      name: "Tochtergemeinden gründen und Älteste einsetzen",
      description: "\"Und sie setzten in jeder Gemeinde Älteste ein\" (Apostelgeschichte 14,23) - statt immer "
          "größer zu werden, gebt ihr eure DNA weiter: neue Gemeinden mit eigener Leitung, die nicht an "
          "euch hängen, sondern an Christus.",
      duration: 30000.0,
      cost: [Time(value: 6.0), Money(value: 10000.0)],
      award: [Member(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.0214)],
    ),
    Task(
      name: "DNA-Transfer Workshop",
      description: "Kernwerte in alle Regionen exportieren, um Einheit zu wahren - die eigentliche "
          "Voraussetzung dafür, dass eine internationale Konferenz die Bewegung zusammenhält statt nur "
          "Menschen physisch an einen Ort zu bringen.",
      duration: 25000.0,
      cost: [Time(value: 5.0), Wisdom(value: 200.0), Faith(value: 200.0)],
      award: [
        Faith(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.075),
        Wisdom(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.04),
      ],
      modifier: [AddTask(task: "Internationale Konferenz")],
    ),
    Task(
      name: "Drehbuch schreiben",
      description: "NEBENSTRANG: Die Grundlage für eine mediale Reichweite legen - erhöht die Sichtbarkeit, "
          "ersetzt aber keine echte Einheit in den Kernwerten.",
      duration: 15000.0,
      cost: [Wisdom(value: 200.0), Time(value: 4.0)],
      award: [Wisdom(value: 100.0)],
      modifier: [
        AddTask(task: "Fernsehsendung produzieren"),
        RemoveTask(task: "Drehbuch schreiben"),
      ],
    ),
    Task(
      name: "Fernsehsendung produzieren",
      description: "Das Evangelium über Massenmedien verbreiten.",
      duration: 30000.0,
      cost: [Money(value: 50000.0), Publicity(value: 500.0)],
      award: [Publicity(value: 1000.0), Member(value: 1.0)], // Pacing
    ),
    Task(
      name: "Internationale Konferenz",
      description: "MEILENSTEIN: Nach erfolgreichem DNA-Transfer trägt eine internationale Konferenz die "
          "gemeinsamen Kernwerte über Landesgrenzen hinweg (Limit 50.000).",
      duration: 60000.0,
      isMilestone: true,
      cost: [Money(value: 540000.0), Publicity(value: 52000.0), Wisdom(value: 10000.0)],
      award: [Member(value: 1.0)],
      modifier: [
        MessageModifier(message: "DURCHBRUCH: Globale Einheit erreicht! Limit auf 50.000 erhöht."),
        SetMax(ressource: "Member", newMax: 50000.0),
        RemoveTask(task: "Internationale Konferenz"),
        AddTask(task: "Internationale Allianz pflegen"),
      ],
    ),
    Task(
      name: "Internationale Allianz pflegen",
      description: "WARTUNG: Unterstützung der weltweiten Partnernetzwerke.",
      duration: 30000.0,
      cost: [Time(value: 4.0)],
      award: [
        Faith(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.06),
        Publicity(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.01),
      ],
    ),
    Task(
      name: "Theologische Grundsatzfrage (Krise)",
      description: "KRISE: Eine DNA-Kontroverse gefährdet die Einheit der Bewegung!",
      duration: 20000.0,
      timeToSolve: 90000.0,
      bypassReservationResources: {"Wisdom", "Faith"},
      cost: [Wisdom(value: 400.0), Faith(value: 500.0)],
      award: [Wisdom(value: 200.0)],
      modifier: [
        MessageModifier(message: "GELÖST: Die Identität der Bewegung wurde erfolgreich verteidigt."),
        RemoveTask(task: "Theologische Grundsatzfrage (Krise)"),
      ],
      missed: [
        SubtractRes(ressources: [Member(value: 500.0), Faith(value: 500.0)]),
        MessageModifier(message: "SPALTUNG: Ungeklärte Fragen führten zu regionalen Abspaltungen."),
        RemoveTask(task: "Theologische Grundsatzfrage (Krise)"),
        AddTask(task: "Theologische Grundsatzfrage (Krise)"),
      ],
    ),
  ],
);
