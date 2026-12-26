import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'dates.dart';
import 'model.dart';
import 'store.dart';

/// Οι αληθινές ειδοποιήσεις Android.
class LocalReminders implements Reminders {
  final _plugin = FlutterLocalNotificationsPlugin();

  /// Το Android επιτρέπει έως 500 προγραμματισμένες ειδοποιήσεις ανά εφαρμογή.
  static const _limit = 400;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'expiries',
      'Λήξεις',
      channelDescription: 'Υπενθυμίσεις πριν λήξει κάτι',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  Future<void> _queue = Future.value();

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  /// Ετοιμάζει τις ειδοποιήσεις. Επιστρέφει το id της λήξης αν η εφαρμογή
  /// άνοιξε επειδή κάποιος πάτησε μια ειδοποίηση.
  Future<int?> init(void Function(int id) onTap) async {
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_ligei'),
      ),
      onDidReceiveNotificationResponse: (response) {
        final id = int.tryParse(response.payload ?? '');
        if (id != null) onTap(id);
      },
    );
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch == null || !launch.didNotificationLaunchApp) return null;
    return int.tryParse(launch.notificationResponse?.payload ?? '');
  }

  @override
  Future<bool> requestPermission() async =>
      await _android?.requestNotificationsPermission() ?? true;

  @override
  Future<bool> enabled() async =>
      await _android?.areNotificationsEnabled() ?? true;

  @override
  Future<void> openSettings() async {
    await _plugin.openAppNotificationSettings();
  }

  @override
  Future<void> sendTest() => _plugin.show(
        id: 0,
        title: 'Οι ειδοποιήσεις δουλεύουν',
        body: 'Έτσι θα σε ειδοποιεί το «Λήγει».',
        notificationDetails: _details,
      );

  /// Σβήνει ό,τι ήταν προγραμματισμένο και το ξαναβάζει από την αρχή, ώστε οι
  /// ειδοποιήσεις να ταιριάζουν πάντα με τη λίστα. Τρέχει μία κλήση τη φορά.
  @override
  Future<void> scheduleAll(List<Expiry> items, int minuteOfDay) {
    final run = _queue.then((_) => _scheduleAll(items, minuteOfDay));
    _queue = run.catchError((Object _) {});
    return run;
  }

  Future<void> _scheduleAll(List<Expiry> items, int minuteOfDay) async {
    await _plugin.cancelAllPendingNotifications();
    final now = DateTime.now();
    final upcoming = [
      for (final item in items)
        for (final days in item.reminders)
          (item: item, days: days, at: item.reminderTime(days, minuteOfDay)),
    ].where((r) => r.at.isAfter(now)).toList()
      ..sort((a, b) => a.at.compareTo(b.at));

    for (final r in upcoming.take(_limit)) {
      await _plugin.zonedSchedule(
        id: r.item.id * 100 + r.days,
        title: r.days == 1
            ? '${r.item.title}: λήγει αύριο'
            : '${r.item.title}: λήγει σε ${r.days} ημέρες',
        body: fullDate(r.item.date),
        payload: '${r.item.id}',
        scheduledDate: tz.TZDateTime.from(r.at, tz.UTC),
        notificationDetails: _details,
        // Χωρίς ειδική άδεια για «ακριβή» ξυπνητήρια. Μπορεί να αργήσει λίγο.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }
}
