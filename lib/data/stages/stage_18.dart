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
import 'package:save_the_world_flutter_app/models/task_activation.modifier.dart';
import 'package:save_the_world_flutter_app/models/time.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/wisdome.ressource.model.dart';
import 'package:save_the_world_flutter_app/data/stages/common_tasks.dart';

final Stage stage18 = Stage(
  level: 18,
  member: 1000000,
  description: "Globale Bewegung Level 2 - Institutionalisierung der Nächstenliebe.",
  activeTasks: [
    "Bibellesen", "Beten", 
    "Schlafen", 
    "Kollekte", 
    "Machbarkeitsstudie Hilfsprojekt",
    "Internationales Hilfswerk gründen",
    "Zurück zur Wurzel des Glaubens",
    "Suppe, Seife, Seelenheil",
  ],
  randomTasks: ["Humanitäre Krise", "Der Heilige Geist möchte wirken"],
  handedOverTasks: [
    "Absolventen in die Regionen aussenden",
  ],
  allTasks: [
    ...fsjQuestline,
    baseBible,
    basePrayer,
    baseSleep,
    collectMoney,
    holySpiritWorking,
    Task(
      name: "Suppe, Seife, Seelenheil",
      description: "\"Ich bin hungrig gewesen und ihr habt mir zu essen gegeben\" (Matthäus 25,35) - das alte "
          "Motto der Heilsarmee: erst satt, dann sauber, dann die gute Nachricht. Hilfe und Evangelium "
          "gehören zusammen, nie das eine ohne das andere.",
      duration: 30000.0,
      cost: [Time(value: 8.0), Money(value: 1000000.0)],
      award: [
        Member(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.0144),
        Faith(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.072),
      ],
    ),
    Task(
      name: "Machbarkeitsstudie Hilfsprojekt",
      description: "BEFÄHIGUNG: Analyse der Bedürfnisse vor Ort, um effektive Hilfe zu leisten.",
      duration: 35000.0,
      cost: [Wisdom(value: 31000.0), Money(value: 8100000.0)],
      award: [Wisdom(value: 11000.0)],
      modifier: [
        AddTask(task: "Großprojekt Wasserversorgung"),
        RemoveTask(task: "Machbarkeitsstudie Hilfsprojekt"),
      ],
    ),
    Task(
      name: "Großprojekt Wasserversorgung",
      description: "SYSTEM: Nachhaltige Hilfe für ganze Regionen schafft massives Ansehen und lässt die "
          "Bewegung äußerlich enorm wachsen - wie bei der Heilsarmee ist es viel einfacher, ein weiteres "
          "Hilfsprojekt zu betreiben, als sich wirklich auf das Geistliche zu konzentrieren. Die Zeit und "
          "Energie, die hier hineinfließen, fehlen anderswo - der Glaube wächst kaum noch mit.",
      duration: 50000.0,
      cost: [Money(value: 12000000.0), Member(value: 1000.0), Time(value: 15.0)],
      award: [
        Publicity(value: 140000.0),
        Faith(value: 76000.0),
        Member(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.05),
      ],
      // VERSUCHUNG: schnelles Wachstum, das später eingeholt werden muss. Die
      // gesunde Wachstumsaufgabe ruht, bis die Folgekrise gelöst oder
      // verstrichen ist - sonst ließe sich beides einfach parallel klicken.
      modifier: [
        MessageModifier(message: "ZULAUF: Ganze Regionen schließen sich an - aber warum sind sie gekommen?"),
        DisableTaskModifier(taskName: "Suppe, Seife, Seelenheil"),
        RemoveTask(task: "Großprojekt Wasserversorgung"),
        AddTask(task: "Nur wegen des Brotes gekommen (Krise)"),
      ],
    ),
    Task(
      name: "Nur wegen des Brotes gekommen (Krise)",
      description: "FOLGE-KRISE: \"Ihr sucht mich nicht, weil ihr Zeichen gesehen habt, sondern weil ihr von dem "
          "Brot gegessen habt und satt geworden seid\" (Johannes 6,26) - viele sind wegen der Hilfe da "
          "und wissen nicht, von wem sie kommt. Nimm dir Zeit, es ihnen zu sagen, sonst gehen sie "
          "wieder.",
      duration: 45000.0,
      timeToSolve: 90000.0,
      cost: [Time(value: 10.0), Faith(value: 1.0, multiplierResourceName: "Faith", multiplierValue: 0.1)],
      bypassReservationResources: {"Faith"},
      modifier: [
        MessageModifier(message: "ANGEKOMMEN: Aus Empfängern von Hilfe werden Menschen, die Jesus kennen."),
        EnableTaskModifier(taskName: "Suppe, Seife, Seelenheil"),
        RemoveTask(task: "Nur wegen des Brotes gekommen (Krise)"),
        AddTask(task: "Machbarkeitsstudie Hilfsprojekt"),
      ],
      missed: [
        SubtractRes(ressources: [Member(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.05)]),
        MessageModifier(message: "WEITERGEZOGEN: Als das Projekt fertig ist, gehen auch die, die seinetwegen kamen."),
        EnableTaskModifier(taskName: "Suppe, Seife, Seelenheil"),
        RemoveTask(task: "Nur wegen des Brotes gekommen (Krise)"),
        AddTask(task: "Machbarkeitsstudie Hilfsprojekt"),
      ],
    ),
    Task(
      name: "Zurück zur Wurzel des Glaubens",
      description: "WARTUNG: Bewusst aus dem Betrieb der Hilfsorganisation heraustreten und sich neu an "
          "der eigentlichen Quelle ausrichten - nicht das Trinkwasser der Großprojekte, sondern "
          "\"lebendiges Wasser\" (Johannes 4,14). Kostet Zeit, die sonst ins nächste Projekt fließen "
          "würde, aber ohne diese Rückbindung trägt die ganze Organisation irgendwann nicht mehr.",
      duration: 20000.0,
      cost: [Time(value: 8.0)],
      award: [Faith(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.24)],
    ),
    Task(
      name: "Internationales Hilfswerk gründen",
      description: "MEILENSTEIN: Gründung einer eigenen NGO zur Skalierung der Hilfe (Limit 1.500.000).",
      duration: 100000.0,
      isMilestone: true,
      cost: [Money(value: 29000000.0), Wisdom(value: 800000.0), Publicity(value: 8400000.0)],
      award: [Member(value: 1.0)],
      modifier: [
        MessageModifier(message: "NGO: Dein Hilfswerk ist nun eine anerkannte globale Macht. Limit 1.500.000!"),
        SetMax(ressource: "Member", newMax: 1500000.0),
        RemoveTask(task: "Internationales Hilfswerk gründen"),
        AddTask(task: "Hilfswerk operativ leiten"),
      ],
    ),
    Task(
      name: "Hilfswerk operativ leiten",
      description: "WARTUNG: Tägliches Management der globalen NGO-Strukturen.",
      duration: 45000.0,
      cost: [Time(value: 4.0), Money(value: 800000.0)],
      award: [
        Publicity(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.075),
        Wisdom(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.0066),
      ],
    ),
    Task(
      name: "Humanitäre Krise",
      description: "KRISE: Eine Katastrophe erfordert sofortige Mobilisierung deiner NGO - die Krise nimmt "
          "dich mit Beschlag und lässt kaum Raum für etwas anderes.",
      duration: 20000.0,
      timeToSolve: 60000.0,
      cost: [Money(value: 6500000.0), Member(value: 2000.0), Time(value: 10.0)],
      bypassReservationResources: {"Money"},
      award: [Publicity(value: 99000.0), Faith(value: 52000.0)],
      modifier: [
        MessageModifier(message: "HELDENHAFT: Deine Bewegung war zuerst vor Ort. Das Vertrauen wächst."),
        RemoveTask(task: "Humanitäre Krise"),
      ],
      missed: [
        SubtractRes(ressources: [Publicity(value: 490000.0), Faith(value: 260000.0)]),
        MessageModifier(message: "KASKADE: Mangelnde Reaktion führt zu einem logistischen Chaos!"),
        RemoveTask(task: "Humanitäre Krise"),
        AddTask(task: "Logistisches Chaos (Krise)"),
      ],
    ),
    Task(
      name: "Logistisches Chaos (Krise)",
      description: "FOLGE-KRISE: Repariere die unterbrochenen Versorgungsketten deiner NGO.",
      duration: 30000.0,
      timeToSolve: 50000.0,
      cost: [Wisdom(value: 20000.0), Money(value: 2700000.0)],
      bypassReservationResources: {"Wisdom", "Money"},
      modifier: [
        MessageModifier(message: "GELÖST: Die Versorgungsketten funktionieren wieder."),
        RemoveTask(task: "Logistisches Chaos (Krise)"),
      ],
      missed: [
        SubtractRes(ressources: [Money(value: 15000000.0), Publicity(value: 740000.0)]),
        RemoveTask(task: "Logistisches Chaos (Krise)"),
        AddTask(task: "Logistisches Chaos (Krise)"),
      ],
    ),
  ],
);
