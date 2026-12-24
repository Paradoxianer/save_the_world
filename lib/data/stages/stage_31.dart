import 'package:save_the_world_flutter_app/data/stages/common_tasks.dart';
import 'package:save_the_world_flutter_app/models/addtask.model.dart';
import 'package:save_the_world_flutter_app/models/autoexecute.model.dart';
import 'package:save_the_world_flutter_app/models/faith.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/member.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/message.modifier.dart';
import 'package:save_the_world_flutter_app/models/multiplyres.model.dart';
import 'package:save_the_world_flutter_app/models/removetask.model.dart';
import 'package:save_the_world_flutter_app/models/stage.model.dart';
import 'package:save_the_world_flutter_app/models/setmax.model.dart';
import 'package:save_the_world_flutter_app/models/subtractres.model.dart';
import 'package:save_the_world_flutter_app/models/task.model.dart';
import 'package:save_the_world_flutter_app/models/time.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/wisdome.ressource.model.dart';

final Stage stage31 = Stage(
  level: 31,
  member: 2560000000,
  description: "Weltkirche Level 2 - Geistliche Kraft in Zeiten der Bedrängnis.",
  activeTasks: [
    "Schlafen",
    "Bibellesen", "Beten",
    "Dienst der Heilung",
    "Geistliche Rüstung anlegen",
    "Jeden zum Jünger-Macher mobilisieren"
  ],
  randomTasks: ["Globale Christenverfolgung (Krise)", "Der Heilige Geist möchte wirken"],
  allTasks: [
    ...fsjQuestline,
    baseBible,
    basePrayer,
    baseSleep,
    holySpiritWorking,
    Task(
      name: "Geistliche Rüstung anlegen",
      description: "BEFÄHIGUNG: Stärkt die innere Widerstandskraft der globalen Gemeinschaft.",
      duration: 100000.0,
      cost: [Faith(value: 540000000.0), Wisdom(value: 79000000.0)],
      award: [Faith(value: 190000000.0)],
      modifier: [
        AddTask(task: "Standhaftigkeit in Verfolgung"),
        RemoveTask(task: "Geistliche Rüstung anlegen"),
      ],
    ),
    Task(
      name: "Standhaftigkeit in Verfolgung",
      description: "MEILENSTEIN: Zeugnis geben bis zum Äußersten (Limit 5.120.000.000).",
      duration: 900000.0,
      isMilestone: true,
      cost: [Faith(value: 72000000000.0), Wisdom(value: 5000000000.0), Time(value: 16.0)],
      award: [Member(value: 1.0)],
      modifier: [
        MessageModifier(message: "ZEUGNIS: Euer Glaube hat die Welt erschüttert. Limit 5,12 Mrd!"),
        SetMax(ressource: "Member", newMax: 5120000000.0),
        RemoveTask(task: "Standhaftigkeit in Verfolgung"),
        AddTask(task: "Märtyrer-Gedenken"),
      ],
    ),
    Task(
      name: "Märtyrer-Gedenken",
      description: "WARTUNG: Bewahrung des Erbes und geistliche Stärkung der Verfolgten.",
      duration: 80000.0,
      cost: [Time(value: 10.0), Faith(value: 150000000.0)],
      award: [
        Faith(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.22),
        Wisdom(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.016),
      ],
    ),
    Task(
      name: "Jeden zum Jünger-Macher mobilisieren",
      description: "BEFÄHIGUNG: Jüngerschaft ist kein Spezialauftrag für wenige Missionare, sondern die "
          "Berufung jedes Einzelnen - Milliarden Mitglieder werden sich bewusst, dass sie selbst dafür "
          "verantwortlich sind, andere zu Jesus zu führen (vgl. Matthäus 28,19-20).",
      duration: 100000.0,
      cost: [Faith(value: 540000000.0), Wisdom(value: 79000000.0)],
      award: [Wisdom(value: 28000000.0)],
      modifier: [
        MessageModifier(message: "AUFGEWECKT: Nicht wenige Spezialisten, sondern Milliarden einzelne Jünger machen jetzt Jünger."),
        // Der Vorgänger bleibt, bis hier der eigene Wachstumsträger bereitsteht.
        RemoveTask(task: "Unerreichte Volksgruppen erreichen"),
        AddTask(task: "Für die eigenen Feinde beten"),
        AddTask(task: "Nächstenliebe überfließen lassen"),
        RemoveTask(task: "Jeden zum Jünger-Macher mobilisieren"),
      ],
    ),
    Task(
      name: "Für die eigenen Feinde beten",
      description: "\"Liebt eure Feinde und betet für die, die euch verfolgen\" (Matthäus 5,44) - gezielt "
          "und beharrlich für die beten, die die Bewegung am heftigsten bekämpfen, in der Erwartung, dass "
          "Jesus ihnen selbst begegnet, so wie einst dem Verfolger Saulus (Apostelgeschichte 9).",
      duration: 30000.0,
      cost: [Time(value: 10.0), Faith(value: 67000000.0)],
      award: [
        Faith(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.1),
        Member(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.00216),
      ],
    ),
    Task(
      name: "Nächstenliebe überfließen lassen",
      description: "Nicht Argumente, sondern gelebte, überfließende Nächstenliebe überzeugt dort, wo Worte "
          "längst nicht mehr gehört werden - konkrete, aufopfernde Liebe im Alltag, die niemand ignorieren "
          "kann.",
      duration: 30000.0,
      cost: [Time(value: 10.0), Faith(value: 67000000.0)],
      award: [
        Faith(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.1),
        Member(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.00216),
      ],
    ),
    Task(
      name: "Dienst der Heilung",
      description: "SYSTEM: Gott tut Wunder weltweit. Zieht Suchende an und generiert Glauben.",
      duration: 150000.0,
      once: true,
      cost: [Faith(value: 1600000000.0), Time(value: 5.0)],
      modifier: [
        AutoExecuteModifier(
          intervalMs: 40000,
          modifiers: [
            MultiplyRes(targetResName: "Member", factorResName: "Member", multiplier: 0.0005),
            MessageModifier(message: "WUNDER: Heilungen ereignen sich auf allen Kontinenten."),
          ]
        ),
        RemoveTask(task: "Dienst der Heilung"),
      ],
    ),
    Task(
      name: "Globale Christenverfolgung (Krise)",
      description: "KRISE: Ein weltweites Bündnis versucht die Kirche auszulöschen! Reagiere mit Sanftmut und Weisheit.",
      duration: 50000.0,
      timeToSolve: 150000.0,
      cost: [Faith(value: 270000000.0), Wisdom(value: 40000000.0)],
      bypassReservationResources: {"Faith", "Wisdom"},
      modifier: [
        MessageModifier(message: "TREUE: Die Kirche ist aus der Krise gestärkt hervorgegangen."),
        RemoveTask(task: "Globale Christenverfolgung (Krise)"),
      ],
      missed: [
        SubtractRes(ressources: [Member(value: 38000000.0), Faith(value: 650000000.0)]),
        MessageModifier(message: "KASKADE: Deine Zentren wurden zerschlagen! Die Kirche muss in den Untergrund."),
        RemoveTask(task: "Globale Christenverfolgung (Krise)"),
        AddTask(task: "Untergrund-Netzwerke aufbauen (Krise)"),
      ],
    ),
    Task(
      name: "Untergrund-Netzwerke aufbauen (Krise)",
      description: "FOLGE-KRISE: Repariere die zerschlagenen Strukturen im Verborgenen.",
      duration: 100000.0,
      timeToSolve: 180000.0,
      cost: [Wisdom(value: 82000000.0), Time(value: 12.0)],
      bypassReservationResources: {"Wisdom"},
      modifier: [
        MessageModifier(message: "WIEDERHERGESTELLT: Die Netzwerke im Untergrund funktionieren."),
        RemoveTask(task: "Untergrund-Netzwerke aufbauen (Krise)"),
      ],
      missed: [
        SubtractRes(ressources: [Member(value: 64000000.0)]),
        RemoveTask(task: "Untergrund-Netzwerke aufbauen (Krise)"),
        AddTask(task: "Untergrund-Netzwerke aufbauen (Krise)"),
      ],
    ),
  ],
);
