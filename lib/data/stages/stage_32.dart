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

final Stage stage32 = Stage(
  level: 32,
  member: 5120000000,
  description: "Weltkirche Level 3 - Die finale Erweckung.",
  activeTasks: [ "Bibellesen", "Beten",
    "Schlafen",
    "Das Erbe der Märtyrer trägt Frucht",
    "Weltweiter Gebetsaufruf",
    "Die Ernte einbringen",
  ],
  randomTasks: ["Globale Apathie (Krise)", "Der Heilige Geist möchte wirken"],
  handedOverTasks: [
    "Unerreichte Volksgruppen erreichen",
    "Für die eigenen Feinde beten",
    "Nächstenliebe überfließen lassen",
  ],
  allTasks: [
    ...fsjQuestline,
    baseBible,
    basePrayer,
    baseSleep,
    holySpiritWorking,
    Task(
      name: "Die Ernte einbringen",
      description: "\"Hebt eure Augen auf und seht auf die Felder: Sie sind schon reif zur Ernte\" (Johannes "
          "4,35) - in der Erweckung fehlen nicht offene Herzen, sondern Hände, die einbringen.",
      duration: 30000.0,
      cost: [Time(value: 10.0), Money(value: 13000000000.0)],
      award: [
        Member(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.00378),
        Faith(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.09),
      ],
    ),
    Task(
      name: "Das Erbe der Märtyrer trägt Frucht",
      description: "WARTUNG: Das Zeugnis der Verfolgten von gestern nährt die Erweckung von heute - "
          "\"das Blut der Märtyrer ist der Same der Kirche\" (Tertullian).",
      duration: 80000.0,
      cost: [Time(value: 10.0), Faith(value: 310000000.0)],
      award: [
        Faith(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.22),
        Wisdom(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.016),
      ],
    ),
    Task(
      name: "Weltweiter Gebetsaufruf",
      description: "BEFÄHIGUNG: Ruft die gesamte Weltkirche zum Gebet für die letzte Ernte.",
      duration: 150000.0,
      cost: [Faith(value: 1100000000.0), Publicity(value: 6600000000.0)],
      award: [Faith(value: 380000000.0)],
      modifier: [
        AddTask(task: "Globale Erweckung entfachen"),
        RemoveTask(task: "Weltweiter Gebetsaufruf"),
      ],
    ),
    Task(
      name: "Globale Erweckung entfachen",
      description: "MEILENSTEIN: Eine beispiellose Welle des Geistes erfasst die Welt (Limit 7.600.000.000).",
      duration: 900000.0,
      isMilestone: true,
      cost: [Faith(value: 170000000000.0), Wisdom(value: 10000000000.0)],
      award: [Member(value: 1.0)],
      modifier: [
        MessageModifier(message: "ERWECKUNG: Die letzte große Ernte hat begonnen! Limit 7,6 Mrd!"),
        SetMax(ressource: "Member", newMax: 7600000000.0),
        RemoveTask(task: "Globale Erweckung entfachen"),
        AddTask(task: "Erweckung bewahren"),
      ],
    ),
    Task(
      name: "Erweckung bewahren",
      description: "WARTUNG: Die Früchte der Erweckung durch Lehre und Gemeinschaft sichern.",
      duration: 120000.0,
      cost: [Time(value: 12.0), Wisdom(value: 19000000.0)],
      award: [
        Faith(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.27),
        Wisdom(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.019),
      ],
    ),
    Task(
      name: "Globale Apathie (Krise)",
      description: "KRISE: Eine Welle der Gleichgültigkeit droht die geistliche Glut zu ersticken!",
      duration: 60000.0,
      timeToSolve: 180000.0,
      cost: [Wisdom(value: 80000000.0), Faith(value: 540000000.0)],
      bypassReservationResources: {"Wisdom", "Faith"},
      modifier: [
        MessageModifier(message: "NEUES FEUER: Die Apathie wurde durchbrochen."),
        RemoveTask(task: "Globale Apathie (Krise)"),
      ],
      missed: [
        SubtractRes(ressources: [Faith(value: 1300000000.0)]),
        MessageModifier(message: "KASKADE: Die Apathie führt zum Verlust der ersten Liebe bei Millionen."),
        RemoveTask(task: "Globale Apathie (Krise)"),
        AddTask(task: "Verlust der ersten Liebe (Krise)"),
      ],
    ),
    Task(
      name: "Verlust der ersten Liebe (Krise)",
      description: "FOLGE-KRISE: Millionen sind geistlich erkaltet. Eine Bußbewegung ist nötig.",
      duration: 120000.0,
      timeToSolve: 180000.0,
      cost: [Faith(value: 700000000.0), Wisdom(value: 100000000.0)],
      bypassReservationResources: {"Faith", "Wisdom"},
      modifier: [
        MessageModifier(message: "UMKEHR: Die Bewegung hat zu ihrer ersten Liebe zurückgefunden."),
        RemoveTask(task: "Verlust der ersten Liebe (Krise)"),
      ],
      missed: [
        SubtractRes(ressources: [Member(value: 130000000.0)]),
        RemoveTask(task: "Verlust der ersten Liebe (Krise)"),
        AddTask(task: "Verlust der ersten Liebe (Krise)"),
      ],
    ),
  ],
);
