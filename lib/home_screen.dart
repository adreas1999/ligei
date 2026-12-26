import 'package:material_ui/material_ui.dart';

import 'dates.dart';
import 'detail_screen.dart';
import 'edit_screen.dart';
import 'model.dart';
import 'settings_screen.dart';
import 'store.dart';
import 'ui.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store});

  final Store store;

  void _push(BuildContext context, Widget screen) => Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => screen),
      );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final today = dateOnly(DateTime.now());
          final soon = <Expiry>[];
          final later = <Expiry>[];
          for (final item in store.items) {
            (daysBetween(today, item.date) <= 30 ? soon : later).add(item);
          }

          return Scaffold(
            body: SafeArea(
              bottom: false,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                children: [
                  Row(
                    children: [
                      Expanded(child: Text('Λήγει', style: t(32, 800))),
                      RoundButton(
                        icon: Icons.tune_rounded,
                        tooltip: 'Ρυθμίσεις',
                        onPressed: () =>
                            _push(context, SettingsScreen(store: store)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (!store.notificationsOn && store.items.isNotEmpty) ...[
                    _NotificationsOff(onTap: store.reminders.openSettings),
                    const SizedBox(height: 20),
                  ],
                  if (store.items.isEmpty) const _Empty(),
                  if (soon.isNotEmpty) ...[
                    const Label('Πλησιάζουν', color: C.red),
                    for (final (i, item) in soon.indexed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _Item(
                          item: item,
                          today: today,
                          big: i == 0,
                          urgent: true,
                          onTap: () => _push(
                              context, DetailScreen(store: store, id: item.id)),
                        ),
                      ),
                    const SizedBox(height: 12),
                  ],
                  if (later.isNotEmpty) ...[
                    const Label('Αργότερα', color: C.muted),
                    for (final item in later)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _Item(
                          item: item,
                          today: today,
                          onTap: () => _push(
                              context, DetailScreen(store: store, id: item.id)),
                        ),
                      ),
                  ],
                ],
              ),
            ),
            bottomNavigationBar: BottomArea(
              child: BigButton(
                label: 'Νέα λήξη',
                icon: Icons.add_rounded,
                onPressed: () => _push(context, EditScreen(store: store)),
              ),
            ),
          );
        },
      );
}

class _Item extends StatelessWidget {
  const _Item({
    required this.item,
    required this.today,
    required this.onTap,
    this.big = false,
    this.urgent = false,
  });

  final Expiry item;
  final DateTime today;
  final VoidCallback onTap;
  final bool big;
  final bool urgent;

  @override
  Widget build(BuildContext context) {
    final left = countdown(today, item.date);
    final expired = item.date.isBefore(today);
    final main = big ? Colors.white : C.ink;
    final accent = big ? Colors.white : (urgent ? C.red : C.ink);
    final secondary = big ? Colors.white : C.muted;

    return Tile(
      onTap: onTap,
      color: big ? C.red : Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: big ? 20 : 14),
      child: Row(
        children: [
          SizedBox(
            width: 76,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                children: [
                  Text(
                    left.number,
                    style: t(big ? 60 : (urgent ? 36 : 26), 800, accent)
                        .copyWith(height: 1.05, letterSpacing: -1),
                  ),
                  Text(left.unit, style: t(14, 700, accent)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: t(big ? 20 : 17, big ? 800 : 700, main)),
                Text(
                  expired
                      ? 'Έληξε στις ${longDate(item.date)}'
                      : (urgent ? fullDate(item.date) : longDate(item.date)),
                  style: t(big ? 15 : 14, 500, secondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) => Tile(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Τι λήγει πρώτο;', style: t(22, 800)),
            const SizedBox(height: 6),
            Text(
              'Πρόσθεσε το ΚΤΕΟ, την ασφάλεια ή το διαβατήριό σου και θα σε '
              'ειδοποιήσουμε εγκαίρως.',
              style: t(16, 500, C.muted),
            ),
          ],
        ),
      );
}

class _NotificationsOff extends StatelessWidget {
  const _NotificationsOff({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tile(
        color: C.ink,
        onTap: onTap,
        child: Row(
          children: [
            const Icon(Icons.notifications_off_outlined, color: Colors.white),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                'Οι ειδοποιήσεις είναι κλειστές. Πάτα εδώ για να τις ανοίξεις.',
                style: t(15, 600, Colors.white),
              ),
            ),
          ],
        ),
      );
}
