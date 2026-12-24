import 'package:save_the_world_flutter_app/data/stages/common_tasks.dart';
import 'package:save_the_world_flutter_app/models/addres.model.dart';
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

final Stage stage16 = Stage(
  level: 16,
  member: 250000,
  description: "Eine Bewegung Level 3 - Koordination kontinentaler Netzwerke.",
  activeTasks: [
    "Bibellesen", "Beten", 
    "Schlafen", 
    "Kollekte", 
    "Strategischen Stab gründen",
    "Kontinentales Netzwerk gründen"
  ],
  randomTasks: ["Spannungen zwischen Kontinental-Leitern (Krise)", "Der Heilige Geist möchte wirken"],
  allTasks: [
    ...fsjQuestline,
    baseBible,
    basePrayer,
    baseSleep,
    collectMoney,
    holySpiritWorking,
    Task(
      name: "Strategischen Stab gründen",
      description: "DELEGATION: Ein Team von Experten übernimmt die globale Planung - dafür braucht es "
          "genug Ansehen, um überhaupt wichtige Köpfe dafür zu gewinnen, dazu erhebliches Kapital und "
          "Weisheit für den Aufbau. Rein administratives Wachstum ohne geistliche Rückkopplung zehrt auf "
          "Dauer am Glauben der Bewegung.",
      duration: 20000.0,
      once: true,
      bypassReservationResources: {"Publicity", "Money", "Wisdom"},
      cost: [Publicity(value: 54000.0), Money(value: 580000.0), Wisdom(value: 5900.0)],
      award: [Time(value: 2.0)],
      modifier: [
        MessageModifier(message: "SYSTEM: Der Stab steht - ab jetzt kann er zu Sitzungen einberufen werden."),
        AddTask(task: "Strategische Sitzung einberufen"),
        AddTask(task: "Ich weiß es besser als der Stab"),
        AddTask(task: "Den Stab ins Gebet führen"),
      ],
    ),
    Task(
      name: "Strategische Sitzung einberufen",
      description: "Der Stab tritt zusammen und beschließt neue automatisierte Abläufe - teuer in der "
          "Vorbereitung, aber jede Sitzung schaltet einen weiteren automatischen Geldgenerator frei. Wer zu "
          "oft und zu hastig einberuft, verbrennt mehr, als er gewinnt - wer abwartet, bis sich genug "
          "angesammelt hat, profitiert von der bereits laufenden Automatisierung.",
      duration: 15000.0,
      costGrowth: 1.15,
      cost: [Money(value: 400000.0), Faith(value: 2000.0)],
      modifier: [
        AutoExecuteModifier(
          intervalMs: 10000,
          modifiers: [
             MultiplyRes(targetResName: "Money", factorResName: "Member", multiplier: 0.12),
          ]
        ),
      ],
    ),
    Task(
      name: "Ich weiß es besser als der Stab",
      description: "VERSUCHUNG: Du setzt dich über den Rat des Stabs hinweg und drückst deine eigene "
          "Agenda durch - die Ergebnisse sind sofort spürbar, aber das Vertrauen im Team bricht weg. Von "
          "jetzt an musst du schwierige Situationen allein bewältigen.",
      duration: 15000.0,
      cost: [Time(value: 4.0)],
      award: [Money(value: 1200000.0), Publicity(value: 110000.0)],
      modifier: [
        MessageModifier(message: "IM ALLEINGANG: Die Zahlen schießen hoch - aber du stehst jetzt allein da."),
        AutoExecuteModifier(
          intervalMs: 10000,
          modifiers: [
             SubtractRes(ressources: [Faith(value: 300.0)]),
          ]
        ),
        RemoveTask(task: "Ich weiß es besser als der Stab"),
        RemoveTask(task: "Den Stab ins Gebet führen"),
        AddTask(task: "Ohne Rückhalt im Stab"),
      ],
    ),
    Task(
      name: "Den Stab ins Gebet führen",
      description: "Statt weiter auf Kennzahlen zu drängen, nimmst du dir mit dem ganzen Stab eine Woche "
          "für Gebet und Fasten - das kostet spürbar Zeit und Geld, und erstmal sieht es nach Stillstand "
          "aus. Aber was auf Gott hört, trägt langfristig mehr Frucht als jede Strategie.",
      duration: 25000.0,
      cost: [Time(value: 15.0), Money(value: 580000.0)],
      award: [Faith(value: 22000.0)],
      modifier: [
        MessageModifier(message: "ANSTRENGEND, ABER TRAGFÄHIG: Der Stab hört gemeinsam auf Gott."),
        AutoExecuteModifier(
          intervalMs: 10000,
          modifiers: [
             AddRes(ressources: [Faith(value: 600.0)]),
          ]
        ),
        RemoveTask(task: "Den Stab ins Gebet führen"),
        RemoveTask(task: "Ich weiß es besser als der Stab"),
        AddTask(task: "Betender und Fastender Stab"),
      ],
    ),
    Task(
      name: "Ohne Rückhalt im Stab",
      description: "FOLGE: Ohne den Rückhalt des Stabs triffst du jede schwierige Entscheidung allein - "
          "das kostet mehr Kraft und Weisheit, als eine einzelne Führungsperson eigentlich tragen sollte.",
      duration: 15000.0,
      timeToSolve: 90000.0,
      bypassReservationResources: {"Wisdom", "Time"},
      cost: [Wisdom(value: 4700.0), Time(value: 8.0)],
      award: [Wisdom(value: 1400.0)],
      modifier: [
        MessageModifier(message: "DURCHGESTANDEN: Diesmal ging es gerade noch gut - allein."),
        RemoveTask(task: "Ohne Rückhalt im Stab"),
      ],
      missed: [
        SubtractRes(ressources: [Faith(value: 52000.0), Member(value: 1000.0)]),
        MessageModifier(message: "ÜBERFORDERT: Ohne den Stab bricht die Entscheidung unter dir zusammen."),
        RemoveTask(task: "Ohne Rückhalt im Stab"),
        AddTask(task: "Ohne Rückhalt im Stab"),
      ],
    ),
    Task(
      name: "Betender und Fastender Stab",
      description: "WARTUNG: Gebet und Fasten sind fester Rhythmus im Stab geworden - Entscheidungen "
          "werden erst geistlich geprüft, dann getroffen.",
      duration: 20000.0,
      cost: [Time(value: 4.0), Wisdom(value: 180.0)],
      award: [
        Wisdom(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.0046),
        Faith(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.06),
        Publicity(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.026),
      ],
    ),
    Task(
      name: "Kontinentales Netzwerk gründen",
      description: "MEILENSTEIN: Formierung einer Allianz über den gesamten Kontinent (Limit 500.000).",
      duration: 70000.0,
      isMilestone: true,
      cost: [
        Money(value: 9800000.0),
        Wisdom(value: 200000.0),
        Publicity(value: 1400000.0),
        Faith(value: 1000000.0),
      ],
      award: [Member(value: 1.0)],
      modifier: [
        MessageModifier(message: "WACHSTUM: Der Kontinent ist vernetzt! Limit auf 500.000 erhöht."),
        SetMax(ressource: "Member", newMax: 500000.0),
        RemoveTask(task: "Kontinentales Netzwerk gründen"),
        AddTask(task: "Netzwerk koordinieren"),
        // Der Vorgänger bleibt, bis hier der eigene Wachstumsträger bereitsteht.
        RemoveTask(task: "Neue Gläubige in Gemeinden verwurzeln"),
        AddTask(task: "Gemeindegründungswellen durchs Netzwerk anstoßen"),
      ],
    ),
    Task(
      name: "Netzwerk koordinieren",
      description: "WARTUNG: Regelmäßige Abstimmung mit den Leitern der einzelnen Kontinental-Regionen - "
          "Zeitzonen, Sprachen und Kulturen machen das aufwendiger, als es von außen aussieht.",
      duration: 30000.0,
      cost: [Time(value: 6.0)],
      award: [
        Faith(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.09),
        Publicity(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.039),
      ],
    ),
    Task(
      name: "Gemeindegründungswellen durchs Netzwerk anstoßen",
      description: "'Die aber, vom Heiligen Geist ausgesandt, kamen nach Seleuzia und von dort weiter...' "
          "(Apostelgeschichte 13,4) - das kontinentale Netzwerk wird wie einst Antiochia zur sendenden "
          "Basis: es identifiziert, beauftragt und schickt gezielt neue Gemeindegründer in noch unerreichte "
          "Regionen, getragen von der ganzen Struktur statt von Einzelnen.",
      duration: 20000.0,
      cost: [Time(value: 6.0), Money(value: 49000.0)],
      award: [Member(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.0138)],
    ),
    Task(
      name: "Spannungen zwischen Kontinental-Leitern (Krise)",
      description: "KRISE: Zwei der neu eingesetzten Kontinental-Leiter geraten in einen offenen "
          "Machtkonflikt um Ressourcen und Ausrichtung. Ohne schnelle Vermittlung drohen ganze Regionen "
          "sich zu spalten.",
      duration: 15000.0,
      timeToSolve: 90000.0,
      bypassReservationResources: {"Wisdom", "Faith"},
      cost: [Wisdom(value: 3000.0), Faith(value: 22000.0)],
      award: [Wisdom(value: 890.0)],
      modifier: [
        MessageModifier(message: "VERSÖHNT: Die Leiter finden zu gemeinsamer Ausrichtung zurück."),
        RemoveTask(task: "Spannungen zwischen Kontinental-Leitern (Krise)"),
      ],
      missed: [
        SubtractRes(ressources: [Publicity(value: 65000.0), Member(value: 3000.0)]),
        MessageModifier(message: "KASKADE: Der ungelöste Konflikt bedroht jetzt den Zusammenhalt des ganzen Netzwerks!"),
        RemoveTask(task: "Spannungen zwischen Kontinental-Leitern (Krise)"),
        AddTask(task: "Netzwerk droht zu zerbrechen (Krise)"), // Kaskade
      ],
    ),
    Task(
      name: "Netzwerk droht zu zerbrechen (Krise)",
      description: "FOLGE-KRISE: Ganze Regionen erwägen offen, sich vom Netzwerk loszusagen - nur "
          "entschlossene, geistlich getragene Vermittlung kann die Einheit noch retten.",
      duration: 25000.0,
      timeToSolve: 100000.0,
      bypassReservationResources: {"Money", "Wisdom", "Faith"},
      cost: [Money(value: 380000.0), Wisdom(value: 3900.0), Faith(value: 28000.0)],
      award: [Wisdom(value: 1200.0)],
      modifier: [
        MessageModifier(message: "BESTANDEN: Die Einheit des Netzwerks ist gerettet - mit Mühe."),
        RemoveTask(task: "Netzwerk droht zu zerbrechen (Krise)"),
      ],
      missed: [
        SubtractRes(ressources: [Member(value: 5000.0), Faith(value: 78000.0)]),
        MessageModifier(message: "ZERBROCHEN: Ganze Regionen lösen sich vom Netzwerk - der Kontinent zerfällt in Einzelteile."),
        RemoveTask(task: "Netzwerk droht zu zerbrechen (Krise)"),
        AddTask(task: "Netzwerk droht zu zerbrechen (Krise)"),
      ],
    ),
  ],
);
