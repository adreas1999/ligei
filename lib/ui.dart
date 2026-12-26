import 'package:material_ui/material_ui.dart';

/// Χρώματα και κοινά στοιχεία που χρησιμοποιούν όλες οι οθόνες.
abstract final class C {
  static const ground = Color(0xFFEEF2F6);
  static const ink = Color(0xFF14213D);
  static const muted = Color(0xFF4A5670);
  static const blue = Color(0xFF1F4FD8);
  static const red = Color(0xFFB42A14);
  static const green = Color(0xFF17694A);
}

TextStyle t(double size, int weight, [Color color = C.ink]) => TextStyle(
      fontFamily: 'Manrope',
      fontSize: size,
      height: 1.35,
      fontWeight: switch (weight) {
        800 => FontWeight.w800,
        700 => FontWeight.w700,
        600 => FontWeight.w600,
        _ => FontWeight.w500,
      },
      color: color,
    );

/// Επιφάνεια με στρογγυλές γωνίες που πατιέται.
class Tile extends StatelessWidget {
  const Tile({
    super.key,
    required this.child,
    this.onTap,
    this.color = Colors.white,
    this.radius = 22,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color color;
  final double radius;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Material(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      );
}

class RoundButton extends StatelessWidget {
  const RoundButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color = C.ink,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) => IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: Icon(icon),
        style: IconButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: color,
          fixedSize: const Size(48, 48),
        ),
      );
}

class BackCircle extends StatelessWidget {
  const BackCircle({super.key, this.color = C.ink});

  final Color color;

  @override
  Widget build(BuildContext context) => RoundButton(
        icon: Icons.arrow_back_rounded,
        tooltip: 'Πίσω',
        color: color,
        onPressed: () => Navigator.pop(context),
      );
}

class BigButton extends StatelessWidget {
  const BigButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.primary = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final style = FilledButton.styleFrom(
      backgroundColor: primary ? C.blue : Colors.white,
      foregroundColor: primary ? Colors.white : C.ink,
      minimumSize: const Size.fromHeight(58),
      shape: const StadiumBorder(),
      textStyle: t(17, 700),
    );
    final text = Text(label, textAlign: TextAlign.center);
    return icon == null
        ? FilledButton(onPressed: onPressed, style: style, child: text)
        : FilledButton.icon(
            onPressed: onPressed,
            style: style,
            icon: Icon(icon, size: 24),
            label: text,
          );
  }
}

/// Το κουμπί ή τα κουμπιά που μένουν σταθερά κάτω.
class BottomArea extends StatelessWidget {
  const BottomArea({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: child,
      );
}

class Label extends StatelessWidget {
  const Label(this.text, {super.key, this.color = C.ink});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Semantics(header: true, child: Text(text, style: t(15, 700, color))),
      );
}

void toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Ερώτηση ναι/όχι. Επιστρέφει true μόνο αν πατηθεί το [action].
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title, style: t(20, 800)),
      content: Text(message, style: t(15, 500, C.muted)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Άκυρο'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(foregroundColor: C.red),
          child: Text(action),
        ),
      ],
    ),
  );
  return answer ?? false;
}

Future<DateTime?> pickDate(BuildContext context, DateTime? initial) {
  final now = DateTime.now();
  final first = DateTime(now.year - 5);
  final last = DateTime(now.year + 40, 12, 31);
  var start = initial ?? now;
  if (start.isBefore(first)) start = first;
  if (start.isAfter(last)) start = last;
  return showDatePicker(
    context: context,
    initialDate: start,
    firstDate: first,
    lastDate: last,
    helpText: 'Πότε λήγει;',
  );
}
