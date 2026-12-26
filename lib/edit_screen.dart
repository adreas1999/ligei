import 'package:material_ui/material_ui.dart';

import 'dates.dart';
import 'model.dart';
import 'store.dart';
import 'ui.dart';

/// Προσθήκη νέας λήξης, ή αλλαγή υπάρχουσας όταν δοθεί [item].
class EditScreen extends StatefulWidget {
  const EditScreen({super.key, required this.store, this.item});

  final Store store;
  final Expiry? item;

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  late Kind _kind = widget.item?.kind ?? Kind.kteo;
  late DateTime? _date = widget.item?.date;
  late final Set<int> _reminders =
      Set.of(widget.item?.reminders ?? reminderOptions.toSet());
  late final _name = TextEditingController(text: widget.item?.name);
  late final _note = TextEditingController(text: widget.item?.note);
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    FocusScope.of(context).unfocus();
    final picked = await pickDate(context, _date);
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _save() async {
    final date = _date;
    if (date == null || _saving) return;
    setState(() => _saving = true);
    final store = widget.store;
    await store.save(Expiry(
      id: widget.item?.id ?? store.nextId(),
      kind: _kind,
      date: date,
      name: _name.text.trim(),
      note: _note.text.trim(),
      reminders: _reminders,
    ));
    if (_reminders.isNotEmpty) await store.askPermission();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final date = _date;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          children: [
            Row(
              children: [
                const BackCircle(),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.item == null ? 'Νέα λήξη' : 'Αλλαγή',
                    style: t(24, 800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Label('Τι λήγει;'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final kind in Kind.values)
                  _Choice(
                    selected: kind == _kind,
                    onTap: () => setState(() => _kind = kind),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 17, vertical: 13),
                    builder: (color) =>
                        Text(kind.label, style: t(15, 700, color)),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            const Label('Πότε;'),
            Tile(
              radius: 20,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              onTap: _chooseDate,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      date == null ? 'Διάλεξε ημερομηνία' : numericDate(date),
                      style: date == null ? t(17, 700, C.blue) : t(26, 800),
                    ),
                  ),
                  const Icon(Icons.calendar_month_rounded, color: C.blue),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Label('Θύμισέ μου πριν από'),
            Row(
              children: [
                for (final (i, days) in reminderOptions.indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _Choice(
                      selected: _reminders.contains(days),
                      onTap: () => setState(() => _reminders.contains(days)
                          ? _reminders.remove(days)
                          : _reminders.add(days)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      builder: (color) => Column(
                        children: [
                          Text('$days', style: t(24, 800, color)),
                          Text(daysWord(days), style: t(13, 600, color)),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 24),
            const Label('Όνομα (προαιρετικά)'),
            _Field(
              controller: _name,
              hint: 'π.χ. Ασφάλεια μηχανής',
              maxLength: 60,
            ),
            const SizedBox(height: 24),
            const Label('Σημείωση (προαιρετικά)'),
            _Field(
              controller: _note,
              hint: 'π.χ. πινακίδα ή αριθμός συμβολαίου',
              maxLength: 500,
              maxLines: 4,
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomArea(
        child: BigButton(
          label: 'Αποθήκευση',
          onPressed: date == null || _saving ? null : _save,
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.selected,
    required this.onTap,
    required this.padding,
    required this.builder,
  });

  final bool selected;
  final VoidCallback onTap;
  final EdgeInsets padding;
  final Widget Function(Color color) builder;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        child: Tile(
          onTap: onTap,
          padding: padding,
          color: selected ? C.ink : Colors.white,
          child: builder(selected ? Colors.white : C.ink),
        ),
      );
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.hint,
    required this.maxLength,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String hint;
  final int maxLength;
  final int maxLines;

  @override
  Widget build(BuildContext context) => TextField(
        controller: controller,
        maxLength: maxLength,
        minLines: 1,
        maxLines: maxLines,
        textCapitalization: TextCapitalization.sentences,
        style: t(16, 600),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: t(15, 500, C.muted),
          counterText: '',
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
        ),
      );
}
