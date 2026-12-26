// Ετοιμάζει τον φάκελο android. Τρέχει με:  dart tool/setup.dart
// Μπορεί να ξανατρέξει χωρίς πρόβλημα.
import 'dart:io';

/// Το μόνιμο όνομα της εφαρμογής στο Play Store είναι $org.ligei.
/// Αλλάζει μόνο ΠΡΙΝ την πρώτη δημοσίευση.
const org = 'gr.ligeiapp';

Future<void> main() async {
  Directory.current = File.fromUri(Platform.script).parent.parent;

  final path = Directory.current.path;
  if (path.runes.any((c) => c > 127) || path.contains(' ')) {
    fail('Ο φάκελος είναι στο: $path\n'
        'Μετέφερέ τον κάπου χωρίς ελληνικά και κενά, π.χ. C:\\dev\\ligei');
  }

  await run('flutter', [
    'create', '--platforms=android', '--project-name=ligei', '--org=$org', '.',
  ]);

  patch('android/app/build.gradle.kts', 'isCoreLibraryDesugaringEnabled', (s) {
    s = swap(s, 'compileSdk = flutter.compileSdkVersion',
        'compileSdk = maxOf(37, flutter.compileSdkVersion)');
    s = swap(s, 'compileOptions {',
        'compileOptions {\n        isCoreLibraryDesugaringEnabled = true');
    return '$s\ndependencies {\n'
        '    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")\n'
        '}\n';
  });

  patch('android/app/src/main/AndroidManifest.xml', 'RECEIVE_BOOT_COMPLETED', (s) {
    s = swap(s, 'android:label="ligei"', 'android:label="Λήγει"');
    s = swap(s, '    <application',
        '    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>\n'
        '    <application');
    return swap(s, '    </application>', '''
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED"/>
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
                <action android:name="android.intent.action.QUICKBOOT_POWERON"/>
                <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
            </intent-filter>
        </receiver>
    </application>''');
  });

  // Λιγότερη μνήμη, για να χτίζεται και σε υπολογιστές με λίγη RAM.
  patch('android/gradle.properties', 'kotlin.daemon.jvmargs', (s) {
    final lines = s.trimRight().split('\n')
      ..removeWhere((line) => line.startsWith('org.gradle.jvmargs='));
    return '${lines.join('\n')}\n'
        'org.gradle.jvmargs=-Xmx3G -XX:MaxMetaspaceSize=1G\n'
        'kotlin.daemon.jvmargs=-Xmx1G\n'
        'org.gradle.workers.max=2\n';
  });

  // Εικονίδια
  final from = Directory('setup/res');
  for (final file in from.listSync(recursive: true).whereType<File>()) {
    final relative = file.path.substring(from.path.length + 1);
    final target = File('android/app/src/main/res/$relative');
    target.parent.createSync(recursive: true);
    file.copySync(target.path);
  }

  stdout.writeln('\nΈτοιμο! Σύνδεσε το κινητό και γράψε:  flutter run');
}

Future<void> run(String command, List<String> arguments) async {
  final process = await Process.start(command, arguments,
      runInShell: true, mode: ProcessStartMode.inheritStdio);
  if (await process.exitCode != 0) fail('Απέτυχε: $command ${arguments.first}');
}

/// Αλλάζει ένα αρχείο, εκτός αν περιέχει ήδη το [done].
void patch(String path, String done, String Function(String) change) {
  final file = File(path);
  if (!file.existsSync()) fail('Λείπει το αρχείο $path');
  final text = file.readAsStringSync().replaceAll('\r\n', '\n');
  if (text.contains(done)) return;
  file.writeAsStringSync(change(text));
}

String swap(String text, String old, String replacement) {
  if (!text.contains(old)) {
    fail('Δεν βρέθηκε το «$old». Στείλε αυτό το μήνυμα στον Claude.');
  }
  return text.replaceFirst(old, replacement);
}

Never fail(String message) {
  stderr.writeln('\nΣΦΑΛΜΑ: $message');
  exit(1);
}
