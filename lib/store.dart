import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'model.dart';

/// Ό,τι χρειάζεται η εφαρμογή από τις ειδοποιήσεις.
/// Τα τεστ βάζουν μια ψεύτικη υλοποίηση στη θέση της αληθινής.
abstract interface class Reminders {
  Future<bool> requestPermission();
  Future<bool> enabled();
  Future<void> openSettings();
  Future<void> sendTest();
  Future<void> scheduleAll(List<Expiry> items, int minuteOfDay);
}

/// Κρατά τις λήξεις, τις αποθηκεύει στο κινητό και ενημερώνει τις ειδοποιήσεις.
class Store extends ChangeNotifier {
  Store(this._prefs, this.reminders) {
    _load();
  }

  static const _dataKey = 'expiries_v1';
  static const _timeKey = 'reminder_minute_v1';
  static const defaultMinute = 10 * 60;

  final SharedPreferences _prefs;
  final Reminders reminders;

  List<Expiry> _items = [];
  int _minuteOfDay = defaultMinute;
  bool notificationsOn = true;

  List<Expiry> get items => List.unmodifiable(_items);
  int get minuteOfDay => _minuteOfDay;

  void _load() {
    _minuteOfDay = _prefs.getInt(_timeKey) ?? defaultMinute;
    final saved = _prefs.getString(_dataKey);
    if (saved == null) return;
    try {
      _items = decode(saved);
    } on FormatException catch (e) {
      // Δεν σβήνουμε τα αρχικά δεδομένα: μένει ένα αντίγραφο για διάσωση.
      debugPrint('Αδύνατη η ανάγνωση των δεδομένων: $e');
      _prefs.setString('${_dataKey}_damaged', saved);
    }
  }

  Expiry? byId(int id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  int nextId() => _items.fold(0, (max, e) => e.id > max ? e.id : max) + 1;

  /// Προσθέτει νέα λήξη ή αντικαθιστά όποια έχει το ίδιο id.
  Future<void> save(Expiry item) =>
      _commit([..._items.where((e) => e.id != item.id), item]);

  Future<void> remove(int id) =>
      _commit(_items.where((e) => e.id != id).toList());

  Future<void> setMinuteOfDay(int minute) async {
    _minuteOfDay = minute;
    notifyListeners();
    await _prefs.setInt(_timeKey, minute);
    await _reschedule();
  }

  Future<void> restore(String backup) => _commit(decode(backup));

  Future<void> _commit(List<Expiry> next) async {
    next.sort((a, b) => a.date.compareTo(b.date));
    _items = next;
    notifyListeners();
    await _prefs.setString(_dataKey, encode());
    await _reschedule();
  }

  /// Τρέχει στο άνοιγμα και κάθε φορά που επιστρέφει κανείς στην εφαρμογή.
  Future<void> refresh() async {
    await _reschedule();
    try {
      notificationsOn = await reminders.enabled();
    } catch (e) {
      debugPrint('Έλεγχος ειδοποιήσεων: $e');
    }
    notifyListeners();
  }

  Future<void> askPermission() async {
    try {
      notificationsOn = await reminders.requestPermission();
    } catch (e) {
      debugPrint('Άδεια ειδοποιήσεων: $e');
    }
    notifyListeners();
  }

  Future<void> _reschedule() async {
    try {
      await reminders.scheduleAll(_items, _minuteOfDay);
    } catch (e) {
      // Η λήξη έχει ήδη αποθηκευτεί. Ξαναδοκιμάζουμε στο επόμενο άνοιγμα.
      debugPrint('Προγραμματισμός ειδοποιήσεων: $e');
    }
  }

  String encode() => const JsonEncoder.withIndent('  ').convert({
        'app': 'ligei',
        'version': 1,
        'items': [for (final e in _items) e.toJson()],
      });

  /// Πετάει [FormatException] αν το κείμενο δεν είναι αντίγραφο του «Λήγει».
  static List<Expiry> decode(String text) {
    final data = jsonDecode(text);
    if (data is! Map || data['app'] != 'ligei' || data['items'] is! List) {
      throw const FormatException('Δεν είναι αρχείο της εφαρμογής');
    }
    final items = [for (final e in data['items'] as List) Expiry.fromJson(e)];
    if (items.map((e) => e.id).toSet().length != items.length) {
      throw const FormatException('Διπλές εγγραφές');
    }
    return items..sort((a, b) => a.date.compareTo(b.date));
  }
}
