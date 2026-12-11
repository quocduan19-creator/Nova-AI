import 'package:firebase_auth/firebase_auth.dart';

/// What the chat feature needs from authentication.
abstract class AuthService {
  Future<String> ensureUid();
  Future<String> idToken();
}

/// INTERIM (until Phase 3 real login): if nobody is signed in, sign in
/// anonymously so each device gets its own private uid for Firestore.
/// Requires "Anonymous" to be enabled in Firebase Console > Authentication > Sign-in method.
class FirebaseAuthService implements AuthService {
  FirebaseAuthService({this.initError});

  /// Non-null when `Firebase.initializeApp()` failed at startup.
  final String? initError;

  Future<User> _user() async {
    if (initError != null) {
      throw StateError('Firebase is not configured. See backend/SETUP.md (step 3).');
    }
    final auth = FirebaseAuth.instance;
    return auth.currentUser ?? (await auth.signInAnonymously()).user!;
  }

  @override
  Future<String> ensureUid() async => (await _user()).uid;

  @override
  Future<String> idToken() async {
    final token = await (await _user()).getIdToken();
    if (token == null) throw StateError('Could not get an ID token.');
    return token;
  }
}
