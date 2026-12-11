import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Error text if `Firebase.initializeApp()` failed at startup (null = OK).
/// Overridden in main.dart.
final firebaseInitErrorProvider = Provider<String?>((ref) => null);
