import 'package:firebase_auth/firebase_auth.dart';

class SessionStorage {
  Future<String?> readToken() async {
    final auth = FirebaseAuth.instance;
    final user = auth.currentUser ?? await auth.authStateChanges().first;
    return user?.uid;
  }

  Future<void> saveToken(String token) async {}

  Future<void> clear() async {
    await FirebaseAuth.instance.signOut();
  }
}