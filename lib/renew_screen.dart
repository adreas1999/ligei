import 'package:material_ui/material_ui.dart';

import 'dates.dart';
import 'model.dart';
import 'store.dart';
import 'ui.dart';

/// Μετά το «Έγινε»: πότε λήγει ξανά;
class RenewScreen extends StatefulWidget {
  const RenewScreen({super.key, required this.store, required this.item});

  final Store store;
  final Expiry item;

  @override
  State<RenewScreen> createState() => _RenewScreenState();
}

class _RenewScreenState extends State<RenewScreen> {
  /// Θέση στα [Kind.renewYears], ή -1 για άλλη ημερομηνία.
  int _selected = 0;
  DateTime? _custom;
  bool _saving = false;

  /// Μετράει από την παλιά λήξη, ή από σήμερα αν έχει περάσει πολύς καιρός.
  DateTime _after(int years) {
    final today = dateOnly(DateTime.now());
    final next = addYears(widget.item.date, years);
    return next.isAfter(today) ? next : addYears(today, years);
  }

  Future<void> _chooseCustom() async {
    final picked = await pickDate(
      context,
      _custom ?? _after(widget.item.kind.renewYears.first),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _custom = picked;
      _selected = -1;
    });
  }

  Future<void> _finish(Future<void> Function() change) async {
    if (_saving) return;
    setState(() => _saving = true);
    await change();
    if (mounted) Navigator.popUntil(context, (route) => route.isFirst);
  }

  void _save() {
    final date = _selected < 0
        ? _custom!
        : _after(widget.item.kind.renewYears[_selected]);
    _finish(() => widget.store.save(widget.item.withDate(date)));
  }

  @override
  Widget build(BuildContext context) {
    final custom = _custom;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          children: [
            const Align(alignment: Alignment.centerLeft, child: BackCircle()),
            const SizedBox(height: 32),
            const Align(
              alignment: Alignment.centerLeft,
              child: CircleAvatar(
                radius: 44,
                backgroundColor: C.green,
                child: Icon(Icons.check_rounded, size: 52, color: Colors.white),
              ),
            ),
            const SizedBox(height: 22),
            Text('Τακτοποιήθηκε!', style: t(32, 800)),
            const SizedBox(height: 4),
            Text(
              '${widget.item.title}: πότε λήγει ξανά;',
              style: t(17, 500, C.muted),
            ),
            const SizedBox(height: 26),
            for (final (i, years) in widget.item.kind.renewYears.indexed)
              _Option(
                label: years == 1 ? 'Σε 1 χρόνο' : 'Σε $years χρόνια',
                date: shortDate(_after(years)),
                selected: _selected == i,
                onTap: () => setState(() => _selected = i),
              ),
            _Option(
              label: 'Άλλη ημερομηνία',
              date: custom == null ? 'Επιλογή' : shortDate(custom),
              selected: _selected == -1,
              onTap: _chooseCustom,
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BigButton(label: 'Αποθήκευση', onPressed: _saving ? null : _save),
            const SizedBox(height: 6),
            TextButton(
              onPressed: _saving
                  ? null
                  : () => _finish(() => widget.store.remove(widget.item.id)),
              style: TextButton.styleFrom(
                foregroundColor: C.ink,
                minimumSize: const Size.fromHeight(48),
                textStyle: t(15, 700),
              ),
              child: const Text('Δεν επαναλαμβάνεται, σβήσε το'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.label,
    required this.date,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String date;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : C.ink;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        button: true,
        selected: selected,
        child: Tile(
          color: selected ? C.ink : Colors.white,
          onTap: onTap,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
          child: Row(
            children: [
              Expanded(child: Text(label, style: t(17, 700, color))),
              Text(date, style: t(15, 600, color)),
            ],
          ),
        ),
      ),
    );
  }
}
