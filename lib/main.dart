import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home_screen.dart';
import 'detail_screen.dart';
import 'notifications.dart';
import 'store.dart';
import 'ui.dart';

final _navigator = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final reminders = LocalReminders();
  final store = Store(await SharedPreferences.getInstance(), reminders);

  void open(int id) {
    if (store.byId(id) == null) return;
    _navigator.currentState?.push(MaterialPageRoute<void>(
      builder: (_) => DetailScreen(store: store, id: id),
    ));
  }

  int? openedFrom;
  try {
    openedFrom = await reminders.init(open);
  } catch (e) {
    // Η λίστα πρέπει να ανοίγει ακόμα κι αν αποτύχουν οι ειδοποιήσεις.
    debugPrint('Εκκίνηση ειδοποιήσεων: $e');
  }

  runApp(LigeiApp(store: store));
  unawaited(store.refresh());
  if (openedFrom case final id?) {
    WidgetsBinding.instance.addPostFrameCallback((_) => open(id));
  }
}

class LigeiApp extends StatefulWidget {
  const LigeiApp({super.key, required this.store});

  final Store store;

  @override
  State<LigeiApp> createState() => _LigeiAppState();
}

class _LigeiAppState extends State<LigeiApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Ξαναμετράει τις ημέρες όταν κάποιος επιστρέφει στην εφαρμογή.
    _lifecycle = AppLifecycleListener(onResume: widget.store.refresh);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Λήγει',
        navigatorKey: _navigator,
        debugShowCheckedModeBanner: false,
        locale: const Locale('el'),
        supportedLocales: const [Locale('el')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: ThemeData(
          fontFamily: 'Manrope',
          scaffoldBackgroundColor: C.ground,
          colorScheme: ColorScheme.fromSeed(
            seedColor: C.blue,
            primary: C.blue,
            onSurface: C.ink,
          ),
        ),
        builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark,
          child: child!,
        ),
        home: HomeScreen(store: widget.store),
      );
}
