import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'providers/firebase_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Uses the native config (android/app/google-services.json, ios GoogleService-Info.plist).
  // If it is missing the app still opens; Chat then shows a clear setup message.
  String? firebaseError;
  try {
    await Firebase.initializeApp();
  } catch (e) {
    firebaseError = e.toString();
  }

  runApp(
    ProviderScope(
      overrides: [firebaseInitErrorProvider.overrideWithValue(firebaseError)],
      child: const NovaApp(),
    ),
  );
}
