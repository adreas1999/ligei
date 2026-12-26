import 'package:flutter_test/flutter_test.dart';
import 'package:ligei/dates.dart';
import 'package:ligei/model.dart';
import 'package:ligei/store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_reminders.dart';

void main() {
  test('μετράει ημέρες και μήνες', () {
    final today = DateTime(2026, 12, 26);
    expect(daysBetween(today, DateTime(2026, 12, 31)), 5);
    expect(daysBetween(today, DateTime(2027, 5, 18)), 143);
    expect(countdown(today, DateTime(2028, 9, 9)), (number: '20', unit: 'μήνες'));
    expect(countdown(today, DateTime(2026, 12, 27)), (number: '1', unit: 'ημέρα'));
  });

  test('η 29η Φεβρουαρίου γίνεται 28η', () {
    expect(addYears(DateTime(2028, 2, 29), 1), DateTime(2029, 2, 28));
    expect(addYears(DateTime(2027, 12, 31), 1), DateTime(2028, 12, 31));
  });

  test('η υπενθύμιση πέφτει στη σωστή μέρα και ώρα', () {
    final item = Expiry(id: 1, kind: Kind.kteo, date: DateTime(2027, 1, 14));
    expect(item.reminderTime(30, 600), DateTime(2026, 12, 15, 10));
  });

  test('αποθηκεύει, ταξινομεί και ξαναδιαβάζει', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final fake = FakeReminders();
    final store = Store(prefs, fake);
    await store.save(
        Expiry(id: 1, kind: Kind.passport, date: DateTime(2028, 9, 9)));
    await store.save(Expiry(
      id: store.nextId(),
      kind: Kind.kteo,
      date: DateTime(2027, 1, 14),
      name: 'Μηχανή',
    ));

    final again = Store(prefs, fake);
    expect(again.items.map((e) => e.title), ['Μηχανή', 'Διαβατήριο']);
    expect(fake.scheduled.length, 2);

    final backup = again.encode();
    await again.remove(1);
    expect(again.items.length, 1);
    await again.restore(backup);
    expect(again.items.length, 2);
  });

  test('απορρίπτει ξένο αρχείο', () {
    expect(() => Store.decode('{"a": 1}'), throwsFormatException);
    expect(() => Store.decode('γεια'), throwsFormatException);
  });
}
