import 'package:ligei/model.dart';
import 'package:ligei/store.dart';

class FakeReminders implements Reminders {
  List<Expiry> scheduled = [];

  @override
  Future<bool> enabled() async => true;
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<void> openSettings() async {}
  @override
  Future<void> sendTest() async {}
  @override
  Future<void> scheduleAll(List<Expiry> items, int minuteOfDay) async =>
      scheduled = items;
}
