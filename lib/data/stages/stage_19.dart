import 'package:save_the_world_flutter_app/data/stages/common_tasks.dart';
import 'package:save_the_world_flutter_app/models/addtask.model.dart';
import 'package:save_the_world_flutter_app/models/autoexecute.model.dart';
import 'package:save_the_world_flutter_app/models/faith.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/member.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/message.modifier.dart';
import 'package:save_the_world_flutter_app/models/money.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/multiplyres.model.dart';
import 'package:save_the_world_flutter_app/models/publicity.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/removetask.model.dart';
import 'package:save_the_world_flutter_app/models/stage.model.dart';
import 'package:save_the_world_flutter_app/models/setmax.model.dart';
import 'package:save_the_world_flutter_app/models/subtractres.model.dart';
import 'package:save_the_world_flutter_app/models/task.model.dart';
import 'package:save_the_world_flutter_app/models/task_activation.modifier.dart';
import 'package:save_the_world_flutter_app/models/time.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/wisdome.ressource.model.dart';

final Stage stage19 = Stage(
  level: 19,
  member: 1500000,
  description: "Globale Bewegung Level 3 - Mediale Macht und Multiplikation.",
  activeTasks: [ "Bibellesen", "Beten",
    "Schlafen",
    "Das Feuer am Brennen halten",
    "Kampagnen-Logistik planen",
    "Internationales Medienhaus gründen",
    "Vom Bildschirm in die Gemeinschaft einladen",
  ],
  randomTasks: ["Globaler PR-Shitstorm (Krise)", "Der Heilige Geist möchte wirken"],
  handedOverTasks: [
    "Suppe, Seife, Seelenheil",
    "Machbarkeitsstudie Hilfsprojekt",
    "Großprojekt Wasserversorgung",
  ],
  allTasks: [
    ...fsjQuestline,
    baseBible,
    basePrayer,
    baseSleep,
    holySpiritWorking,
    Task(
      name: "Vom Bildschirm in die Gemeinschaft einladen",
      description: "\"Kommt und seht!\" (Johannes 1,39) - wer euch nur vom Bildschirm kennt, hat von Jesus "
          "gehört, aber noch keine Gemeinde erlebt. Jede Sendung endet deshalb mit einer Einladung an "
          "einen echten Tisch in der Nähe.",
      duration: 30000.0,
      cost: [Time(value: 8.0), Publicity(value: 160000.0)],
      award: [Member(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.00594)],
    ),
    Task(
      name: "Das Feuer am Brennen halten",
      description: "WARTUNG: \"Den Geist löscht nicht aus\" (1. Thessalonicher 5,19) - inmitten von "
          "Sendeplänen und Reichweiten-Statistiken bewusst Raum für echte Anbetung und Gebet lassen, "
          "damit die Botschaft, die gesendet wird, noch von echtem Feuer getragen ist und nicht nur von "
          "Technik und Reichweite.",
      duration: 18000.0,
      cost: [Time(value: 6.0)],
      award: [Faith(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.18)],
    ),
    Task(
      name: "Kampagnen-Logistik planen",
      description: "BEFÄHIGUNG: Schafft die technische Basis für weltweite Medienpräsenz.",
      duration: 40000.0,
      cost: [Money(value: 22000000.0), Wisdom(value: 64000.0)],
      award: [Wisdom(value: 22000.0)],
      modifier: [
        AddTask(task: "Weltweite Kampagne ausstrahlen"),
        RemoveTask(task: "Kampagnen-Logistik planen"),
      ],
    ),
    Task(
      name: "Weltweite Kampagne ausstrahlen",
      description: "SYSTEM: Millionen von Menschen erreichen das Evangelium über alle Kanäle - Reichweite "
          "wächst spürbar, aber Reichweite allein ist nicht dasselbe wie geistliche Tiefe. Die Produktion "
          "kostet Zeit, die dann für echte Begegnung mit Gott fehlt.",
      duration: 60000.0,
      cost: [Money(value: 22000000.0), Publicity(value: 1300000.0), Time(value: 10.0)],
      award: [
        Member(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.02),
        Publicity(value: 450000.0),
      ],
      // VERSUCHUNG: schnelles Wachstum, das später eingeholt werden muss. Die
      // gesunde Wachstumsaufgabe ruht, bis die Folgekrise gelöst oder
      // verstrichen ist - sonst ließe sich beides einfach parallel klicken.
      modifier: [
        MessageModifier(message: "REICHWEITE: Millionen schalten ein und sagen Ja - vor dem Bildschirm."),
        DisableTaskModifier(taskName: "Vom Bildschirm in die Gemeinschaft einladen"),
        RemoveTask(task: "Weltweite Kampagne ausstrahlen"),
        AddTask(task: "Strohfeuer ohne Wurzeln (Krise)"),
      ],
    ),
    Task(
      name: "Strohfeuer ohne Wurzeln (Krise)",
      description: "FOLGE-KRISE: \"Er hat keine Wurzel in sich, sondern er ist wetterwendisch\" (Matthäus 13,21) "
          "- die Begeisterung war echt, aber niemand ist da, der weitergeht. Ohne Begleitung ist sie so "
          "schnell verflogen, wie sie kam.",
      duration: 45000.0,
      timeToSolve: 90000.0,
      cost: [Time(value: 10.0), Faith(value: 1.0, multiplierResourceName: "Faith", multiplierValue: 0.1)],
      bypassReservationResources: {"Faith"},
      modifier: [
        MessageModifier(message: "WURZELN GESCHLAGEN: Aus Zuschauern sind Geschwister geworden."),
        EnableTaskModifier(taskName: "Vom Bildschirm in die Gemeinschaft einladen"),
        RemoveTask(task: "Strohfeuer ohne Wurzeln (Krise)"),
        AddTask(task: "Kampagnen-Logistik planen"),
      ],
      missed: [
        SubtractRes(ressources: [Member(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.02)]),
        MessageModifier(message: "VERFLOGEN: Die Sendung ist vorbei, und mit ihr die Begeisterung."),
        EnableTaskModifier(taskName: "Vom Bildschirm in die Gemeinschaft einladen"),
        RemoveTask(task: "Strohfeuer ohne Wurzeln (Krise)"),
        AddTask(task: "Kampagnen-Logistik planen"),
      ],
    ),
    Task(
      name: "Internationales Medienhaus gründen",
      description: "MEILENSTEIN: Eigene Sendeanstalten zur Sicherung der globalen Botschaft (Limit "
          "2.500.000). Ein Mediennetzwerk dieser Größe entwickelt eine eigene Schwerkraft - Sendequoten "
          "und Formate drohen wichtiger zu werden als das, was eigentlich gesagt werden soll.",
      duration: 120000.0,
      isMilestone: true,
      cost: [
        Money(value: 190000000.0),
        Wisdom(value: 1500000.0),
        Publicity(value: 4700000.0),
        Faith(value: 29000000.0),
      ],
      award: [Member(value: 1.0)],
      modifier: [
        MessageModifier(message: "MEDIENMACHT: Ihr seid nun ein globaler Informationslieferant. Limit 2.500.000!"),
        SetMax(ressource: "Member", newMax: 2500000.0),
        AutoExecuteModifier(
          intervalMs: 12000,
          modifiers: [
            MultiplyRes(targetResName: "Publicity", factorResName: "Member", multiplier: 0.05),
            SubtractRes(ressources: [Faith(value: 600.0)]),
          ]
        ),
        RemoveTask(task: "Internationales Medienhaus gründen"),
        AddTask(task: "Mediale Reichweite sichern"),
      ],
    ),
    Task(
      name: "Mediale Reichweite sichern",
      description: "WARTUNG: Stetiger Betrieb des internationalen Mediennetzwerks.",
      duration: 50000.0,
      cost: [Time(value: 4.0), Money(value: 1800000.0)],
      award: [
        Publicity(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.12),
        Wisdom(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.0066),
      ],
    ),
    Task(
      name: "Globaler PR-Shitstorm (Krise)",
      description: "KRISE: Eine koordinierte Attacke gegen die Bewegung verbreitet sich rasend schnell!",
      duration: 15000.0,
      timeToSolve: 40000.0, // Sehr schnell
      cost: [Wisdom(value: 32000.0), Publicity(value: 340000.0)],
      bypassReservationResources: {"Wisdom", "Publicity"},
      award: [Wisdom(value: 9500.0)],
      modifier: [
        MessageModifier(message: "BERUHIGT: Souveräne Kommunikation hat den Sturm gestoppt."),
        RemoveTask(task: "Globaler PR-Shitstorm (Krise)"),
      ],
      missed: [
        SubtractRes(ressources: [Publicity(value: 1500000.0), Member(value: 10000.0)]),
        MessageModifier(message: "KASKADE: Der Vertrauensverlust führt zum Rückzug wichtiger Geldgeber!"),
        RemoveTask(task: "Globaler PR-Shitstorm (Krise)"),
        AddTask(task: "Sponsoren-Rückzug (Krise)"),
      ],
    ),
    Task(
      name: "Sponsoren-Rückzug (Krise)",
      description: "FOLGE-KRISE: Wichtige Finanzquellen versiegen aufgrund des PR-Schadens.",
      duration: 30000.0,
      timeToSolve: 60000.0,
      cost: [Publicity(value: 840000.0), Money(value: 9000000.0)],
      bypassReservationResources: {"Publicity", "Money"},
      modifier: [
        MessageModifier(message: "GEKLÄRT: Das Vertrauen der Geldgeber wurde mühsam wiederhergestellt."),
        RemoveTask(task: "Sponsoren-Rückzug (Krise)"),
      ],
      missed: [
        SubtractRes(ressources: [Money(value: 40000000.0), Faith(value: 840000.0)]),
        RemoveTask(task: "Sponsoren-Rückzug (Krise)"),
        AddTask(task: "Sponsoren-Rückzug (Krise)"),
      ],
    ),
  ],
);
