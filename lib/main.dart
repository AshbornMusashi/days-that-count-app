// Days That Count - app entry point.
// The rest of the code lives in core/, models/, services/, widgets/ and screens/.
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'core/firebase_options.dart';
import 'core/theme.dart';
import 'screens/auth_screen.dart';
import 'screens/lock_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: currentFirebaseOptions);
  Future<void> main() async {
    WidgetsFlutterBinding.ensureInitialized();
    await Firebase.initializeApp(options: currentFirebaseOptions);
    runApp(const DaysThatCountApp());
  }

  runApp(const DaysThatCountApp());
}

class DaysThatCountApp extends StatelessWidget {
  const DaysThatCountApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Days That Count',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const LockGate(child: AuthGate()),
    );
  }
}
