import 'package:save_the_world_flutter_app/data/stages/common_tasks.dart';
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

final Stage stage30 = Stage(
  level: 30,
  member: 1280000000,
  description: "Weltkirche Level 1 - Finale globale Strukturen.",
  activeTasks: [ "Bibellesen", "Beten",
    "Schlafen",
    "Kontrolle loslassen, Gott vertrauen",
    "Die neue Generation im Bund ausbilden",
    "Unerreichte Volksgruppen erreichen",
  ],
  randomTasks: ["Globale Pandemie (Krise)", "Der Heilige Geist möchte wirken"],
  handedOverTasks: [
    "Bibelkreise in der Muttersprache entstehen lassen",
  ],
  retiresTasksBefore: 26,
  retirementMessage: "Satzung und Strategie liegen jetzt bei einem weltweiten Leitungsteam. Dir bleibt, was "
      "am Anfang stand: beten und vertrauen.",
  allTasks: [
    ...fsjQuestline,
    baseBible,
    basePrayer,
    baseSleep,
    holySpiritWorking,
    Task(
      name: "Unerreichte Volksgruppen erreichen",
      description: "\"... das Evangelium zu predigen, wo Christi Name noch nicht bekannt war\" (Römer 15,20) - "
          "noch immer gibt es Völker ohne eine einzige Gemeinde in ihrer Mitte. Der Weg zu ihnen ist "
          "der langsamste, und er wird bis zuletzt gebraucht.",
      duration: 30000.0,
      cost: [Time(value: 10.0), Money(value: 3100000000.0)],
      award: [
        Member(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.00521),
        Faith(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.09),
      ],
    ),
    Task(
      name: "Kontrolle loslassen, Gott vertrauen",
      description: "WARTUNG: Bei dieser Größe lässt sich nichts mehr zentral steuern oder \"stabilisieren\" "
          "- nur das bewusste Loslassen der Kontrolle und das Vertrauen, dass Gott selbst trägt, was kein "
          "Mensch mehr überblicken kann.",
      duration: 20000.0,
      cost: [Time(value: 10.0), Faith(value: 77000000.0)],
      award: [Faith(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.45)],
    ),
    Task(
      name: "Die neue Generation im Bund ausbilden",
      description: "BEFÄHIGUNG: Der Bund lebt nur weiter, wenn die neue Generation ihn nicht nur erbt, "
          "sondern selbst durchlebt - Gebet, Fasten, Lehre und Jüngerschaft neu entdeckt, nicht nur "
          "überliefert bekommt.",
      duration: 150000.0,
      cost: [Faith(value: 280000000.0), Wisdom(value: 39000000.0)],
      award: [Wisdom(value: 14000000.0)],
      modifier: [
        AddTask(task: "Ein Leib aus allen Völkern und Sprachen"),
        RemoveTask(task: "Die neue Generation im Bund ausbilden"),
      ],
    ),
    Task(
      name: "Ein Leib aus allen Völkern und Sprachen",
      description: "MEILENSTEIN: Aus allen Nationen, Stämmen, Völkern und Sprachen (vgl. Offenbarung 7,9) - "
          "der Bund trägt jetzt wirklich die ganze bewohnte Erde (Limit 2.560.000.000).",
      duration: 1200000.0,
      isMilestone: true,
      cost: [
        Faith(value: 36000000000.0),
        Wisdom(value: 2100000000.0),
        Time(value: 16.0),
        Publicity(value: 67000000000.0),
      ],
      award: [Member(value: 1.0)],
      modifier: [
        MessageModifier(message: "GESCHAFFT: Aus allen Nationen und Sprachen ein Leib in Jesus. Limit 2,56 Mrd!"),
        SetMax(ressource: "Member", newMax: 2560000000.0),
        RemoveTask(task: "Ein Leib aus allen Völkern und Sprachen"),
        AddTask(task: "Den Bund über alle Generationen wahren"),
      ],
    ),
    Task(
      name: "Den Bund über alle Generationen wahren",
      description: "WARTUNG: Gebet, Fasten, Lehre und gelebte Jüngerschaft bleiben die tragenden Säulen - "
          "über Generationen, Kulturen und Sprachen hinweg.",
      duration: 100000.0,
      cost: [Time(value: 12.0)],
      award: [
        Faith(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.18),
        Publicity(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.45),
      ],
    ),
    Task(
      name: "Globale Pandemie (Krise)",
      description: "KRISE: Ein unbekanntes Virus legt die Welt lahm - und in der Bewegung bricht sofort "
          "Streit aus: Sollen strikte Regeln gelten, oder ist Gottvertrauen die einzig richtige Antwort? "
          "Wie du reagierst, entscheidet mehr als nur über die Pandemie.",
      duration: 5000.0,
      cost: [Time(value: 2.0)],
      modifier: [
        AddTask(task: "Zwischen den Lagern vermitteln"),
        AddTask(task: "Zur Umkehr aufrufen"),
        RemoveTask(task: "Globale Pandemie (Krise)"),
      ],
    ),
    Task(
      name: "Zwischen den Lagern vermitteln",
      description: "KRISE: Manche fordern strikte Maßnahmen, andere sehen darin mangelndes Gottvertrauen - "
          "die Lager driften auseinander. Praktische Vermittlung hält die Bewegung zusammen, auch wenn sie "
          "die tiefere Frage nicht beantwortet.",
      duration: 80000.0,
      timeToSolve: 200000.0,
      cost: [Money(value: 20000000000.0), Member(value: 1000000.0)],
      bypassReservationResources: {"Money"},
      award: [Publicity(value: 360000000.0)],
      modifier: [
        MessageModifier(message: "VERMITTELT: Die Lager halten notdürftig zusammen - die eigentliche Frage bleibt offen."),
        RemoveTask(task: "Zwischen den Lagern vermitteln"),
        RemoveTask(task: "Zur Umkehr aufrufen"),
      ],
      missed: [
        SubtractRes(ressources: [Member(value: 19000000.0), Faith(value: 340000000.0)]),
        MessageModifier(message: "KASKADE: Die Pandemie hat zu einem globalen Wirtschafts-Kollaps geführt!"),
        RemoveTask(task: "Zwischen den Lagern vermitteln"),
        RemoveTask(task: "Zur Umkehr aufrufen"),
        AddTask(task: "Globaler Wirtschafts-Kollaps (Krise)"),
      ],
    ),
    Task(
      name: "Zur Umkehr aufrufen",
      description: "Ist diese Krise vielleicht genau der Ruf Gottes zur Umkehr, den prophetische Stimmen "
          "seit jeher in nationalen Katastrophen erkannt haben? Statt nur zu vermitteln, ruft die Bewegung "
          "öffentlich zur echten Umkehr zu Gott auf - riskant, aber wenn es trägt, verändert es alles.",
      duration: 80000.0,
      cost: [Faith(value: 430000000.0)],
      award: [Faith(value: 570000000.0), Member(value: 50000000.0), Publicity(value: 3000000000.0)],
      modifier: [
        MessageModifier(message: "ERWECKUNG: Aus der Krise wird eine geistliche Erweckung - Millionen kehren um!"),
        RemoveTask(task: "Zur Umkehr aufrufen"),
        RemoveTask(task: "Zwischen den Lagern vermitteln"),
      ],
    ),
    Task(
      name: "Globaler Wirtschafts-Kollaps (Krise)",
      description: "FOLGE-KRISE: Weltweite Armut und Hunger bedrohen die Stabilität.",
      duration: 100000.0,
      timeToSolve: 180000.0,
      cost: [Money(value: 16000000000.0), Wisdom(value: 26000000.0)],
      bypassReservationResources: {"Money", "Wisdom"},
      modifier: [
        MessageModifier(message: "GELÖST: Deine Bewegung hat die Weltwirtschaft wieder aufgebaut."),
        RemoveTask(task: "Globaler Wirtschafts-Kollaps (Krise)"),
      ],
      missed: [
        SubtractRes(ressources: [Member(value: 32000000.0)]),
        RemoveTask(task: "Globaler Wirtschafts-Kollaps (Krise)"),
        AddTask(task: "Globaler Wirtschafts-Kollaps (Krise)"),
      ],
    ),
  ],
);
