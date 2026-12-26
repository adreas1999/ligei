import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'dates.dart';
import 'edit_screen.dart';
import 'model.dart';
import 'renew_screen.dart';
import 'store.dart';
import 'ui.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.store, required this.id});

  final Store store;
  final int id;

  Future<void> _delete(BuildContext context, Expiry item) async {
    final yes = await confirm(
      context,
      title: 'Διαγραφή;',
      message: 'Θα σβηστούν το «${item.title}» και οι υπενθυμίσεις του.',
      action: 'Διαγραφή',
    );
    if (!yes || !context.mounted) return;
    Navigator.pop(context);
    await store.remove(item.id);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final item = store.byId(id);
          if (item == null) return const Scaffold();

          final today = dateOnly(DateTime.now());
          final days = daysBetween(today, item.date);
          final left = countdown(today, item.date);
          final color = days <= 30 ? C.red : C.ink;
          final caption = switch (days) {
            0 => 'λήγει σήμερα',
            < 0 => '${left.unit} από τη λήξη',
            _ => '${left.unit} ακόμα',
          };

          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light,
            child: Scaffold(
              body: ListView(
                padding: EdgeInsets.zero,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(32),
                      ),
                    ),
                    padding: EdgeInsets.fromLTRB(
                        20, MediaQuery.paddingOf(context).top + 20, 20, 30),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            BackCircle(color: color),
                            RoundButton(
                              icon: Icons.delete_outline_rounded,
                              tooltip: 'Διαγραφή',
                              color: color,
                              onPressed: () => _delete(context, item),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        Text(item.title, style: t(24, 800, Colors.white)),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                left.number,
                                style: t(120, 800, Colors.white)
                                    .copyWith(height: 1.05, letterSpacing: -5),
                              ),
                              const SizedBox(width: 14),
                              Text(caption, style: t(24, 700, Colors.white)),
                            ],
                          ),
                        ),
                        Text(
                          fullDate(item.date),
                          style: t(17, 600, Colors.white),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Label('Υπενθυμίσεις'),
                        Tile(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 8),
                          child: Column(
                            children: [
                              if (item.reminders.isEmpty)
                                const _Line('Δεν έχεις βάλει υπενθύμιση', ''),
                              for (final d in reminderOptions)
                                if (item.reminders.contains(d))
                                  _reminderLine(item, d),
                            ],
                          ),
                        ),
                        if (item.note.isNotEmpty) ...[
                          const SizedBox(height: 22),
                          const Label('Σημείωση'),
                          SelectableText(
                            item.note,
                            style: t(16, 500, C.muted),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              bottomNavigationBar: BottomArea(
                child: Row(
                  children: [
                    Expanded(
                      child: BigButton(
                        label: 'Αλλαγή',
                        primary: false,
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                EditScreen(store: store, item: item),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: BigButton(
                        label: 'Έγινε',
                        icon: Icons.check_rounded,
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                RenewScreen(store: store, item: item),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );

  Widget _reminderLine(Expiry item, int days) {
    final at = item.reminderTime(days, store.minuteOfDay);
    final passed = at.isBefore(DateTime.now());
    return _Line(
      '$days ${daysWord(days)} πριν',
      passed ? 'Πέρασε' : '${shortDate(at)}, ${two(at.hour)}:${two(at.minute)}',
      faded: passed,
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.left, this.right, {this.faded = false});

  final String left;
  final String right;
  final bool faded;

  @override
  Widget build(BuildContext context) {
    final style = faded ? t(15, 500, C.muted) : t(15, 700);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(child: Text(left, style: style)),
          Text(right, style: style),
        ],
      ),
    );
  }
}
