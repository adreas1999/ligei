import 'dates.dart';

enum Kind {
  kteo('ΚΤΕΟ', [2, 1]),
  insurance('Ασφάλεια', [1, 2]),
  roadTax('Τέλη κυκλοφορίας', [1, 2]),
  passport('Διαβατήριο', [10, 5]),
  warranty('Εγγύηση', [1, 2]),
  other('Άλλο', [1, 2]);

  const Kind(this.label, this.renewYears);

  final String label;

  /// Οι επιλογές που δείχνει η οθόνη «Έγινε». Η πρώτη είναι προεπιλεγμένη.
  final List<int> renewYears;
}

/// Πόσες ημέρες πριν μπορεί να σταλεί υπενθύμιση.
const reminderOptions = [30, 7, 1];

class Expiry {
  const Expiry({
    required this.id,
    required this.kind,
    required this.date,
    this.name = '',
    this.note = '',
    this.reminders = const {30, 7, 1},
  });

  final int id;
  final Kind kind;
  final DateTime date;
  final String name;
  final String note;
  final Set<int> reminders;

  String get title => name.isEmpty ? kind.label : name;

  Expiry withDate(DateTime newDate) => Expiry(
        id: id,
        kind: kind,
        date: dateOnly(newDate),
        name: name,
        note: note,
        reminders: reminders,
      );

  /// Πότε στέλνεται η υπενθύμιση [daysBefore] ημέρες πριν.
  DateTime reminderTime(int daysBefore, int minuteOfDay) => DateTime(
        date.year,
        date.month,
        date.day - daysBefore,
        minuteOfDay ~/ 60,
        minuteOfDay % 60,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'category': kind.name,
        'date': isoDate(date),
        'name': name,
        'note': note,
        'reminders': reminders.toList(),
      };

  /// Πετάει [FormatException] αν τα δεδομένα δεν είναι έγκυρα.
  factory Expiry.fromJson(Object? json) {
    if (json is! Map) throw const FormatException('Μη έγκυρη εγγραφή');
    final id = json['id'];
    final date = json['date'];
    final reminders = json['reminders'];
    if (id is! int || id < 1 || date is! String || reminders is! List) {
      throw const FormatException('Μη έγκυρη εγγραφή');
    }
    return Expiry(
      id: id,
      kind: Kind.values.firstWhere(
        (c) => c.name == json['category'],
        orElse: () => Kind.other,
      ),
      date: dateOnly(DateTime.parse(date)),
      name: json['name'] is String ? json['name'] as String : '',
      note: json['note'] is String ? json['note'] as String : '',
      reminders: reminders.whereType<int>().where(reminderOptions.contains).toSet(),
    );
  }
}
