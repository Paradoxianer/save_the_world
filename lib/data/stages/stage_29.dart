import 'package:save_the_world_flutter_app/data/stages/common_tasks.dart';
import 'package:save_the_world_flutter_app/models/addtask.model.dart';
import 'package:save_the_world_flutter_app/models/faith.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/member.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/message.modifier.dart';
import 'package:save_the_world_flutter_app/models/money.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/publicity.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/removetask.model.dart';
import 'package:save_the_world_flutter_app/models/setmax.model.dart';
import 'package:save_the_world_flutter_app/models/stage.model.dart';
import 'package:save_the_world_flutter_app/models/subtractres.model.dart';
import 'package:save_the_world_flutter_app/models/task.model.dart';
import 'package:save_the_world_flutter_app/models/time.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/wisdome.ressource.model.dart';

final Stage stage29 = Stage(
  level: 29,
  member: 640000000,
  description: "Fast eine Weltkirche - Gottes Wort in jeder Muttersprache.",
  activeTasks: [
    "Bibellesen", "Beten",
    "Schlafen",
    "Kollekte",
    "Bibelkreise in der Muttersprache entstehen lassen",
    "Übersetzer unter den Völkern berufen",
  ],
  randomTasks: ["Streit um die richtige Übersetzung (Krise)", "Der Heilige Geist möchte wirken"],
  handedOverTasks: [
    "Stiftungsmittel für Mission an der Basis freigeben",
    "Die nächste Generation in den Bund hineinrufen",
  ],
  allTasks: [
    ...fsjQuestline,
    baseBible,
    basePrayer,
    baseSleep,
    collectMoney,
    holySpiritWorking,
    Task(
      name: "Bibelkreise in der Muttersprache entstehen lassen",
      description: "Wo Menschen Gottes Wort in ihrer Herzenssprache lesen, entstehen Gemeinden, die niemand von "
          "außen gründen musste.",
      duration: 30000.0,
      cost: [Time(value: 10.0), Money(value: 1500000000.0)],
      award: [
        Member(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.00575),
        Faith(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.09),
      ],
    ),
    Task(
      name: "Übersetzer unter den Völkern berufen",
      description: "BEFÄHIGUNG: Nicht von außen übersetzen, sondern Menschen aus jedem Volk zurüsten, Gottes "
          "Wort in ihre eigene Sprache zu bringen.",
      duration: 150000.0,
      cost: [Faith(value: 140000000.0), Wisdom(value: 20000000.0)],
      award: [Wisdom(value: 7000000.0)],
      modifier: [
        AddTask(task: "Das Wort Gottes in jeder Muttersprache"),
        RemoveTask(task: "Übersetzer unter den Völkern berufen"),
      ],
    ),
    Task(
      name: "Das Wort Gottes in jeder Muttersprache",
      description: "MEILENSTEIN: \"Wir hören sie in unsern Sprachen die großen Taten Gottes verkünden\" "
          "(Apostelgeschichte 2,11) (Limit 1.280.000.000).",
      duration: 1050000.0,
      isMilestone: true,
      cost: [
        Faith(value: 15000000000.0),
        Wisdom(value: 940000000.0),
        Time(value: 16.0),
        Money(value: 420000000000.0),
      ],
      award: [Member(value: 1.0)],
      modifier: [
        MessageModifier(message: "PFINGSTEN GEHT WEITER: Jedes Volk hört Gottes Wort in seiner Sprache. Limit 1,28 Mrd!"),
        SetMax(ressource: "Member", newMax: 1280000000.0),
        RemoveTask(task: "Das Wort Gottes in jeder Muttersprache"),
        AddTask(task: "Das Wort verständlich auslegen"),
      ],
    ),
    Task(
      name: "Das Wort verständlich auslegen",
      description: "WARTUNG: \"Sie legten das Buch des Gesetzes Gottes klar und verständlich aus\" (Nehemia 8,8).",
      duration: 80000.0,
      cost: [Time(value: 12.0)],
      award: [
        Faith(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.18),
        Wisdom(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.013),
      ],
    ),
    Task(
      name: "Streit um die richtige Übersetzung (Krise)",
      description: "KRISE: Um einzelne Worte entbrennt ein Streit, der das gemeinsame Zeugnis überdeckt.",
      duration: 40000.0,
      timeToSolve: 110000.0,
      cost: [Wisdom(value: 16000000.0)],
      bypassReservationResources: {"Wisdom"},
      award: [Faith(value: 33000000.0)],
      modifier: [
        MessageModifier(message: "GEKLÄRT: Nicht das eine richtige Wort, sondern der eine Herr verbindet die Übersetzungen."),
        RemoveTask(task: "Streit um die richtige Übersetzung (Krise)"),
      ],
      missed: [
        SubtractRes(ressources: [
          Member(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.02),
          Publicity(value: 870000000.0),
        ]),
        MessageModifier(message: "ZERSTRITTEN: Während um Worte gekämpft wird, hören Menschen auf zuzuhören."),
        RemoveTask(task: "Streit um die richtige Übersetzung (Krise)"),
      ],
    ),
  ],
);
