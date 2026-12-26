import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'dates.dart';
import 'store.dart';
import 'ui.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.store});

  final Store store;

  Future<void> _changeTime(BuildContext context) async {
    final now = store.minuteOfDay;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: now ~/ 60, minute: now % 60),
      helpText: 'Ώρα ειδοποιήσεων',
    );
    if (picked != null) {
      await store.setMinuteOfDay(picked.hour * 60 + picked.minute);
    }
  }

  Future<void> _test(BuildContext context) async {
    await store.askPermission();
    if (!store.notificationsOn) {
      await store.reminders.openSettings();
      return;
    }
    try {
      await store.reminders.sendTest();
      if (context.mounted) toast(context, 'Στάλθηκε. Δες τις ειδοποιήσεις σου.');
    } catch (e) {
      debugPrint('Δοκιμαστική ειδοποίηση: $e');
      if (context.mounted) toast(context, 'Η ειδοποίηση δεν στάλθηκε.');
    }
  }

  Future<void> _export(BuildContext context) async {
    try {
      final saved = await FilePicker.saveFile(
        fileName: 'ligei-${isoDate(DateTime.now())}.json',
        bytes: Uint8List.fromList(utf8.encode(store.encode())),
        mimeType: 'application/json',
      );
      if (saved != null && context.mounted) {
        toast(context, 'Το αντίγραφο αποθηκεύτηκε.');
      }
    } catch (e) {
      debugPrint('Εξαγωγή: $e');
      if (context.mounted) toast(context, 'Το αντίγραφο δεν αποθηκεύτηκε.');
    }
  }

  Future<void> _import(BuildContext context) async {
    try {
      final file = await FilePicker.pickFile();
      if (file == null) return;
      final text = utf8.decode(await file.readAsBytes());
      final count = Store.decode(text).length;
      if (!context.mounted) return;
      final yes = await confirm(
        context,
        title: 'Επαναφορά;',
        message: 'Το αρχείο έχει $count λήξεις. Θα πάρουν τη θέση των '
            '${store.items.length} που έχεις τώρα.',
        action: 'Επαναφορά',
      );
      if (!yes) return;
      await store.restore(text);
      if (context.mounted) toast(context, 'Έγινε η επαναφορά.');
    } on FormatException {
      if (context.mounted) {
        toast(context, 'Αυτό το αρχείο δεν είναι αντίγραφο του «Λήγει».');
      }
    } catch (e) {
      debugPrint('Επαναφορά: $e');
      if (context.mounted) toast(context, 'Το αρχείο δεν άνοιξε.');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: ListenableBuilder(
            listenable: store,
            builder: (context, _) => ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    const BackCircle(),
                    const SizedBox(width: 12),
                    Expanded(child: Text('Ρυθμίσεις', style: t(24, 800))),
                  ],
                ),
                const SizedBox(height: 24),
                const Label('Ειδοποιήσεις'),
                _Row(
                  title: 'Ώρα',
                  value: '${two(store.minuteOfDay ~/ 60)}:'
                      '${two(store.minuteOfDay % 60)}',
                  onTap: () => _changeTime(context),
                ),
                _Row(
                  title: 'Στείλε μου μια δοκιμαστική',
                  onTap: () => _test(context),
                ),
                Text(
                  'Μπορεί να έρθουν λίγο αργότερα από την ώρα που διάλεξες. Αν '
                  'δεν έρχονται καθόλου, δώσε στο «Λήγει» απεριόριστη χρήση '
                  'μπαταρίας από τις ρυθμίσεις του κινητού.',
                  style: t(14, 500, C.muted),
                ),
                const SizedBox(height: 28),
                const Label('Αντίγραφο ασφαλείας'),
                _Row(
                  title: 'Αποθήκευση σε αρχείο',
                  onTap: () => _export(context),
                ),
                _Row(
                  title: 'Επαναφορά από αρχείο',
                  onTap: () => _import(context),
                ),
              ],
            ),
          ),
        ),
      );
}

class _Row extends StatelessWidget {
  const _Row({required this.title, required this.onTap, this.value});

  final String title;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Tile(
          onTap: onTap,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 17),
          child: Row(
            children: [
              Expanded(child: Text(title, style: t(16, 700))),
              if (value case final v?)
                Text(v, style: t(17, 800, C.blue))
              else
                const Icon(Icons.chevron_right_rounded, color: C.muted),
            ],
          ),
        ),
      );
}
