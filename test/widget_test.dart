import 'package:flutter_test/flutter_test.dart';
import 'package:ligei/main.dart';
import 'package:ligei/model.dart';
import 'package:ligei/store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_reminders.dart';

void main() {
  testWidgets('το «Έγινε» μεταφέρει τη λήξη', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = Store(await SharedPreferences.getInstance(), FakeReminders());
    final now = DateTime.now();
    final date = DateTime(now.year, now.month, now.day + 5);
    await store.save(Expiry(id: 1, kind: Kind.roadTax, date: date));

    await tester.pumpWidget(LigeiApp(store: store));
    expect(find.text('Πλησιάζουν'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);

    await tester.tap(find.text('Τέλη κυκλοφορίας'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Έγινε'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Αποθήκευση'));
    await tester.pumpAndSettle();

    expect(store.items.single.date.year, date.year + 1);
    expect(find.text('Αργότερα'), findsOneWidget);
  });
}
