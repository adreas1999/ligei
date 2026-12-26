/// Βοηθητικές συναρτήσεις για ημερομηνίες (χωρίς ώρα) στα ελληνικά.
library;

const _months = [
  'Ιανουαρίου', 'Φεβρουαρίου', 'Μαρτίου', 'Απριλίου', 'Μαΐου', 'Ιουνίου',
  'Ιουλίου', 'Αυγούστου', 'Σεπτεμβρίου', 'Οκτωβρίου', 'Νοεμβρίου', 'Δεκεμβρίου',
];
const _shortMonths = [
  'Ιαν', 'Φεβ', 'Μαρ', 'Απρ', 'Μαΐ', 'Ιουν',
  'Ιουλ', 'Αυγ', 'Σεπ', 'Οκτ', 'Νοε', 'Δεκ',
];
const _weekdays = [
  'Δευτέρα', 'Τρίτη', 'Τετάρτη', 'Πέμπτη', 'Παρασκευή', 'Σάββατο', 'Κυριακή',
];

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Πόσες ημερολογιακές ημέρες απέχει το [to] από το [from].
/// Γίνεται σε UTC για να μην επηρεάζει η αλλαγή θερινής ώρας.
int daysBetween(DateTime from, DateTime to) =>
    DateTime.utc(to.year, to.month, to.day)
        .difference(DateTime.utc(from.year, from.month, from.day))
        .inDays;

/// Προσθέτει χρόνια. Η 29η Φεβρουαρίου γίνεται 28η όταν δεν υπάρχει.
DateTime addYears(DateTime d, int years) {
  final lastDay = DateTime(d.year + years, d.month + 1, 0).day;
  return DateTime(d.year + years, d.month, d.day > lastDay ? lastDay : d.day);
}

/// Ολόκληροι μήνες από το [from] ως το [to].
int monthsBetween(DateTime from, DateTime to) {
  final months = (to.year - from.year) * 12 + to.month - from.month;
  return to.day < from.day ? months - 1 : months;
}

String longDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

String fullDate(DateTime d) => '${_weekdays[d.weekday - 1]} ${longDate(d)}';

String shortDate(DateTime d) => '${d.day} ${_shortMonths[d.month - 1]} ${d.year}';

String two(int n) => n.toString().padLeft(2, '0');

String numericDate(DateTime d) => '${two(d.day)}/${two(d.month)}/${d.year}';

String isoDate(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${two(d.month)}-${two(d.day)}';

String daysWord(int n) => n == 1 ? 'ημέρα' : 'ημέρες';

/// Ο μεγάλος αριθμός και η λέξη από κάτω, π.χ. («5», «ημέρες»).
({String number, String unit}) countdown(DateTime today, DateTime date) {
  final days = daysBetween(today, date);
  if (days > 365) return (number: '${monthsBetween(today, date)}', unit: 'μήνες');
  final n = days.abs();
  return (number: '$n', unit: daysWord(n));
}
