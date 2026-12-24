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
import 'package:save_the_world_flutter_app/models/time.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/wisdome.ressource.model.dart';
import 'package:save_the_world_flutter_app/data/stages/common_tasks.dart';

final Stage stage25 = Stage(
  level: 25,
  member: 40000000,
  description: "Globaler Beeinflusser Level 3 - Die globale Durchdringung beginnt.",
  activeTasks: [
    "Bibellesen", "Beten", 
    "Schlafen", 
    "Kollekte", 
    "Globales Jüngerschafts-Netzwerk", 
    "Kontinentale Strategieplanung",
    "Wie Sauerteig die Welt durchdringen",
  ],
  randomTasks: ["Währungskrise (Krise)", "Der Heilige Geist möchte wirken"],
  handedOverTasks: [
    "Ein Schritt im Vertrauen wagen",
  ],
  allTasks: [
    ...fsjQuestline,
    baseBible,
    basePrayer,
    baseSleep,
    holySpiritWorking,
    collectMoney,
    Task(
      name: "Wie Sauerteig die Welt durchdringen",
      description: "\"Das Himmelreich gleicht einem Sauerteig\" (Matthäus 13,33) - niemand sieht ihn arbeiten, "
          "und doch durchdringt er den ganzen Teig. So wächst die Bewegung jetzt: von Mensch zu Mensch, "
          "ohne Bühne und ohne Schlagzeile.",
      duration: 30000.0,
      cost: [Time(value: 8.0)],
      award: [
        Member(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.00657),
        Faith(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.072),
      ],
    ),
    Task(
      name: "Globales Jüngerschafts-Netzwerk",
      description: "DELEGATION: Dezentrale Strukturen zur Begleitung von Millionen Gläubigen weltweit.",
      duration: 150000.0,
      cost: [Wisdom(value: 2500000.0), Money(value: 3400000000.0)],
      modifier: [
        MessageModifier(message: "MULTIPLIKATION: Das Netzwerk wächst nun eigenständig durch Jüngerschaft."),
        AutoExecuteModifier(
          intervalMs: 40000,
          modifiers: [
            // Bewusst an die Mitgliederzahl gekoppelt: am gehorteten Glauben
            // (hundertfacher Bestand) hängend verdoppelte es die Bewegung in
            // Minuten und machte jede eigene Wachstumsaufgabe bedeutungslos.
            MultiplyRes(targetResName: "Member", factorResName: "Member", multiplier: 0.0005),
          ]
        ),
        RemoveTask(task: "Globales Jüngerschafts-Netzwerk"),
      ],
    ),
    Task(
      name: "Kontinentale Strategieplanung",
      description: "BEFÄHIGUNG: Erarbeitet die Vision für den Sprung auf 100 Millionen Mitglieder.",
      duration: 150000.0,
      cost: [Wisdom(value: 1900000.0), Time(value: 12.0)],
      award: [Wisdom(value: 440000.0)],
      modifier: [
        AddTask(task: "Weltweite Allianz festigen"),
        RemoveTask(task: "Kontinentale Strategieplanung"),
      ],
    ),
    Task(
      name: "Weltweite Allianz festigen",
      description: "MEILENSTEIN: Offizieller Zusammenschluss aller kontinentalen Verbände (Limit 80.000.000).",
      duration: 250000.0,
      isMilestone: true,
      cost: [
        Money(value: 17000000000.0),
        Wisdom(value: 44000000.0),
        Publicity(value: 970000000.0),
        Faith(value: 790000000.0),
      ],
      award: [Member(value: 1.0)],
      modifier: [
        MessageModifier(message: "DURCHBRUCH: Die globale Allianz ist unerschütterlich. Limit 80.000.000!"),
        SetMax(ressource: "Member", newMax: 80000000.0),
        RemoveTask(task: "Weltweite Allianz festigen"),
        AddTask(task: "Allianz operativ führen"),
      ],
    ),
    Task(
      name: "Allianz operativ führen",
      description: "WARTUNG: Tägliche Abstimmung der weltweiten Kirchenleitung.",
      duration: 60000.0,
      cost: [Time(value: 10.0)],
      award: [
        Faith(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.15),
        Publicity(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.31),
      ],
    ),
    Task(
      name: "Währungskrise (Krise)",
      description: "KRISE: Instabile Märkte bedrohen die globalen Rücklagen der Allianz!",
      duration: 30000.0,
      timeToSolve: 80000.0,
      cost: [Wisdom(value: 630000.0), Money(value: 340000000.0)],
      bypassReservationResources: {"Wisdom", "Money"},
      modifier: [
        MessageModifier(message: "STABILISIERT: Kluge Umschichtungen haben den Staatsbankrott abgewendet."),
        RemoveTask(task: "Währungskrise (Krise)"),
      ],
      missed: [
        SubtractRes(ressources: [Money(value: 800000000.0), Publicity(value: 48000000.0)]),
        MessageModifier(message: "FINANZKOLLAPS: Massive Verluste schränken die globale Handlungsfähigkeit ein!"),
        RemoveTask(task: "Währungskrise (Krise)"),
        AddTask(task: "Währungskrise (Krise)"),
      ],
    ),
  ],
);
