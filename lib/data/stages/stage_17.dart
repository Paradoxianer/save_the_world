import 'package:save_the_world_flutter_app/models/addtask.model.dart';
import 'package:save_the_world_flutter_app/models/autoexecute.model.dart';
import 'package:save_the_world_flutter_app/models/faith.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/member.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/message.modifier.dart';
import 'package:save_the_world_flutter_app/models/money.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/removetask.model.dart';
import 'package:save_the_world_flutter_app/models/stage.model.dart';
import 'package:save_the_world_flutter_app/models/setmax.model.dart';
import 'package:save_the_world_flutter_app/models/subtractres.model.dart';
import 'package:save_the_world_flutter_app/models/task.model.dart';
import 'package:save_the_world_flutter_app/models/time.ressource.model.dart';
import 'package:save_the_world_flutter_app/models/wisdome.ressource.model.dart';
import 'package:save_the_world_flutter_app/data/stages/common_tasks.dart';

final Stage stage17 = Stage(
  level: 17,
  member: 500000,
  description: "Globale Bewegung Level 1 - Wissenschaftliche Sicherung der Lehre für kommende Generationen.",
  activeTasks: [
    "Bibellesen", "Beten",
    "Schlafen",
    "Lehrmaterial für die nächste Generation entwickeln",
    "Ein weltweites Ältestenkonzil einberufen",
    "Bibelschulen zur Theologischen Fakultät umbauen",
    "Absolventen in die Regionen aussenden",
  ],
  randomTasks: ["Lehrstreit gefährdet die Einheit (Krise)", "Der Heilige Geist möchte wirken"],
  handedOverTasks: [
    "Neue Gläubige in Gemeinden verwurzeln",
    "Gemeindegründungswellen durchs Netzwerk anstoßen",
  ],
  retiresTasksBefore: 14,
  retirementMessage: "Konferenzen und Regionen liegen jetzt in den Händen deiner Regionalleiter.",
  allTasks: [
    ...fsjQuestline,
    baseBible,
    basePrayer,
    baseSleep,
    collectMoney,
    holySpiritWorking,
    Task(
      name: "Absolventen in die Regionen aussenden",
      description: "Zwei Jahre lehrte Paulus in der Schule des Tyrannus, \"sodass alle, die in der Provinz Asien "
          "wohnten, das Wort des Herrn hörten\" (Apostelgeschichte 19,10) - gesicherte Lehre wächst "
          "erst, wenn die Absolventen hinausgehen.",
      duration: 30000.0,
      cost: [Time(value: 6.0), Money(value: 340000.0)],
      award: [Member(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.0161)],
    ),
    Task(
      name: "Lehrmaterial für die nächste Generation entwickeln",
      description: "BEFÄHIGUNG: Was in den Bibel-, Propheten- und Lobpreisschulen an Substanz gewachsen "
          "ist, muss jetzt in vermittelbares Material gefasst werden - verständlich für neue Kulturen, "
          "ohne den Kern zu verwässern.",
      duration: 30000.0,
      cost: [Wisdom(value: 16000.0), Money(value: 2700000.0)],
      award: [Wisdom(value: 5500.0)],
      modifier: [
        AddTask(task: "Das Glaubensfundament dokumentieren"),
        RemoveTask(task: "Lehrmaterial für die nächste Generation entwickeln"),
      ],
    ),
    Task(
      name: "Ein weltweites Ältestenkonzil einberufen",
      description: "'Die Apostel aber und die Ältesten kamen zusammen, um über diese Frage zu beraten' "
          "(Apostelgeschichte 15,6) - Vertreter aus allen Kontinenten kommen zusammen, um gemeinsam die "
          "Lehre für kommende Generationen zu klären und zu festigen.",
      duration: 25000.0,
      cost: [Time(value: 8.0), Money(value: 690000.0), Faith(value: 24000.0)],
      award: [Wisdom(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.026)],
    ),
    Task(
      name: "Das Glaubensfundament dokumentieren",
      description: "SYSTEM: Die Kernlehre wird so dokumentiert, dass sie über Generationen und Kulturen "
          "hinweg verständlich bleibt - das kostet nicht nur Geld und Wissen, sondern echte geistliche "
          "Klarheit.",
      duration: 40000.0,
      cost: [Money(value: 2700000.0), Wisdom(value: 16000.0), Faith(value: 120000.0)],
      award: [Wisdom(value: 5500.0), Faith(value: 42000.0)],
      modifier: [
        MessageModifier(message: "FUNDAMENT GELEGT: Die Kernlehre ist jetzt tragfähig dokumentiert."),
        RemoveTask(task: "Das Glaubensfundament dokumentieren"),
      ],
    ),
    Task(
      name: "Bibelschulen zur Theologischen Fakultät umbauen",
      description: "MEILENSTEIN: Aus den einzelnen Bibel-, Propheten- und Lobpreisschulen wird eine "
          "wissenschaftlich anerkannte Theologische Fakultät - Absicherung der Lehre für Generationen "
          "(Limit 1.000.000). Aber reines Kopfwissen erstarrt: eine Fakultät braucht immer wieder neue "
          "geistliche Ausrichtung, sonst verliert sie genau das, was sie eigentlich bewahren soll.",
      duration: 95000.0,
      isMilestone: true,
      cost: [Money(value: 34000000.0), Wisdom(value: 450000.0), Faith(value: 3100000.0)],
      award: [Member(value: 1.0)],
      modifier: [
        MessageModifier(message: "BILDUNG: Die Bibelschulen sind jetzt eine anerkannte Fakultät. Limit 1.000.000!"),
        SetMax(ressource: "Member", newMax: 1000000.0),
        AutoExecuteModifier(
          intervalMs: 12000,
          modifiers: [
            SubtractRes(ressources: [Faith(value: 600.0)]),
          ]
        ),
        RemoveTask(task: "Bibelschulen zur Theologischen Fakultät umbauen"),
        AddTask(task: "Fakultät wissenschaftlich leiten"),
        AddTask(task: "Die Fakultät geistlich neu ausrichten"),
      ],
    ),
    Task(
      name: "Fakultät wissenschaftlich leiten",
      description: "WARTUNG: Stetige Forschung und Lehre zur Bewahrung der DNA.",
      duration: 40000.0,
      cost: [Time(value: 2.0), Wisdom(value: 330.0)],
      award: [
        Wisdom(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.0033),
        Faith(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.045),
      ],
    ),
    Task(
      name: "Die Fakultät geistlich neu ausrichten",
      description: "WARTUNG: Wissenschaftliche Arbeit an der Lehre kann leicht zu reiner Kopfarbeit "
          "erstarren - immer wieder braucht es bewusste Neuausrichtung auf Gott, sonst verliert die "
          "Fakultät genau die geistliche Substanz, die sie eigentlich bewahren soll.",
      duration: 25000.0,
      cost: [Time(value: 5.0)],
      award: [Faith(value: 1.0, multiplierResourceName: "Member", multiplierValue: 0.15)],
    ),
    Task(
      name: "Lehrstreit gefährdet die Einheit (Krise)",
      description: "KRISE: Unterschiedliche Auslegungen der Kernlehre drohen die Bewegung zu spalten - nur "
          "eine gemeinsame, geistlich fundierte Klärung kann die Einheit bewahren.",
      duration: 20000.0,
      timeToSolve: 90000.0,
      bypassReservationResources: {"Wisdom", "Faith"},
      cost: [Wisdom(value: 7900.0), Faith(value: 60000.0)],
      award: [Wisdom(value: 2400.0)],
      modifier: [
        MessageModifier(message: "GEKLÄRT: Gemeinsames Verständnis der Kernlehre wiederhergestellt."),
        RemoveTask(task: "Lehrstreit gefährdet die Einheit (Krise)"),
      ],
      missed: [
        SubtractRes(ressources: [Member(value: 7500.0), Faith(value: 140000.0)]),
        MessageModifier(message: "KASKADE: Ganze Gruppen ziehen mit eigener Lehrauslegung von dannen!"),
        RemoveTask(task: "Lehrstreit gefährdet die Einheit (Krise)"),
        AddTask(task: "Die Bewegung spaltet sich (Krise)"), // Kaskade
      ],
    ),
    Task(
      name: "Die Bewegung spaltet sich (Krise)",
      description: "FOLGE-KRISE: Ganze Gruppen lösen sich mit eigener Lehrauslegung von der Bewegung - nur "
          "klare, aber demütige theologische Führung kann größeren Schaden noch abwenden.",
      duration: 30000.0,
      timeToSolve: 110000.0,
      bypassReservationResources: {"Money", "Wisdom", "Faith"},
      cost: [Money(value: 1800000.0), Wisdom(value: 10000.0), Faith(value: 78000.0)],
      award: [Wisdom(value: 3100.0)],
      modifier: [
        MessageModifier(message: "BESTANDEN: Einheit trotz Vielfalt bewahrt."),
        RemoveTask(task: "Die Bewegung spaltet sich (Krise)"),
      ],
      missed: [
        SubtractRes(ressources: [Member(value: 12000.0), Faith(value: 220000.0)]),
        MessageModifier(message: "SCHISMA: Die Bewegung zerbricht in konkurrierende Lehrrichtungen."),
        RemoveTask(task: "Die Bewegung spaltet sich (Krise)"),
        AddTask(task: "Die Bewegung spaltet sich (Krise)"),
      ],
    ),
  ],
);
