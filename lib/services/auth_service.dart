import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../core/constants/role_constants.dart';
import '../core/network/firebase_error.dart';
import '../models/user_model.dart';

class AuthException implements Exception {
  final String message;

  const AuthException(this.message);
}

class StaffException implements Exception {
  final String message;

  const StaffException(this.message);
}

class AuthResult {
  final String token;
  final UserModel user;

  const AuthResult({required this.token, required this.user});
}

class DemoAccount {
  final UserRole role;
  final String identifier;
  final String password;

  const DemoAccount({
    required this.role,
    required this.identifier,
    required this.password,
  });
}

class AuthService {
  static const String _secondaryAppName = 'staffCreator';
  static const String _invalidMessage = 'Email/username atau password salah';

  static const List<DemoAccount> demoAccounts = [
    DemoAccount(role: UserRole.kasir, identifier: 'kasir@stockaja.com', password: 'kasir123'),
    DemoAccount(role: UserRole.gudang, identifier: 'gudang@stockaja.com', password: 'gudang123'),
    DemoAccount(role: UserRole.manager, identifier: 'manager@stockaja.com', password: 'manager123'),
  ];

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  UserModel _toUser(String id, Map<String, dynamic> data) {
    final roleName = data['role'] as String?;
    final role = UserRole.values.firstWhere(
      (item) => item.name == roleName,
      orElse: () => UserRole.kasir,
    );
    return UserModel(
      id: id,
      name: data['name'] as String? ?? '-',
      username: data['username'] as String? ?? '-',
      email: data['email'] as String? ?? '-',
      role: role,
      isActive: data['isActive'] as bool? ?? true,
    );
  }

  Future<UserModel?> _loadProfile(String uid) async {
    final snapshot = await _db.collection('users').doc(uid).get();
    final data = snapshot.data();
    if (data == null) return null;
    return _toUser(snapshot.id, data);
  }

  String _authMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-email':
        return _invalidMessage;
      case 'user-disabled':
        return 'Akun dinonaktifkan. Hubungi Manager';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi beberapa saat lagi';
      case 'network-request-failed':
        return 'Tidak dapat terhubung ke server. Periksa koneksi internet';
      default:
        return 'Gagal masuk (${error.code})';
    }
  }

  String _staffAuthMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'Email sudah terdaftar';
      case 'invalid-email':
        return 'Format email tidak valid';
      case 'weak-password':
        return 'Password terlalu lemah (minimal 6 karakter)';
      case 'network-request-failed':
        return 'Tidak dapat terhubung ke server. Periksa koneksi internet';
      default:
        return 'Gagal membuat akun (${error.code})';
    }
  }

  Future<AuthResult> login(String identifier, String password) async {
    final key = identifier.trim().toLowerCase();
    try {
      var email = key;
      if (!key.contains('@')) {
        final snapshot = await _db.collection('usernames').doc(key).get();
        final mapped = snapshot.data()?['email'] as String?;
        if (mapped == null) throw const AuthException(_invalidMessage);
        email = mapped;
      }
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final uid = credential.user!.uid;
      final user = await _loadProfile(uid);
      if (user == null) {
        await _auth.signOut();
        throw const AuthException('Profil akun tidak ditemukan. Hubungi Manager');
      }
      if (!user.isActive) {
        await _auth.signOut();
        throw const AuthException('Akun dinonaktifkan. Hubungi Manager');
      }
      return AuthResult(token: uid, user: user);
    } on AuthException {
      rethrow;
    } on FirebaseAuthException catch (error) {
      throw AuthException(_authMessage(error));
    } on FirebaseException catch (error) {
      throw AuthException(firebaseMessage(error));
    } catch (_) {
      throw const AuthException('Terjadi kesalahan saat masuk. Coba lagi');
    }
  }

  Future<UserModel?> validateToken(String token) async {
    final current = _auth.currentUser;
    if (current == null || current.uid != token) return null;
    try {
      final user = await _loadProfile(token);
      if (user == null || !user.isActive) {
        await _auth.signOut();
        return null;
      }
      return user;
    } on FirebaseException {
      return null;
    }
  }

  Future<List<UserModel>> fetchStaff() async {
    try {
      final snapshot = await _db.collection('users').get();
      final list = snapshot.docs
          .map((doc) => _toUser(doc.id, doc.data()))
          .toList()
        ..sort((a, b) {
          final byRole = a.role.index.compareTo(b.role.index);
          return byRole != 0 ? byRole : a.name.compareTo(b.name);
        });
      return List<UserModel>.unmodifiable(list);
    } on FirebaseException catch (error) {
      throw StaffException(firebaseMessage(error));
    }
  }

  Future<FirebaseApp> _secondaryApp() async {
    for (final app in Firebase.apps) {
      if (app.name == _secondaryAppName) return app;
    }
    return Firebase.initializeApp(
      name: _secondaryAppName,
      options: Firebase.app().options,
    );
  }

  Future<void> _rollback(
    UserCredential? credential,
    FirebaseAuth? secondaryAuth,
  ) async {
    try {
      await credential?.user?.delete();
    } catch (_) {}
    try {
      await secondaryAuth?.signOut();
    } catch (_) {}
  }

  Future<UserModel> createStaff({
    required String name,
    required String username,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    final usernameKey = username.trim().toLowerCase();
    final emailKey = email.trim().toLowerCase();
    UserCredential? credential;
    FirebaseAuth? secondaryAuth;
    try {
      final existing = await _db.collection('usernames').doc(usernameKey).get();
      if (existing.exists) {
        throw const StaffException('Username sudah digunakan');
      }
      final secondary = await _secondaryApp();
      secondaryAuth = FirebaseAuth.instanceFor(app: secondary);
      credential = await secondaryAuth.createUserWithEmailAndPassword(
        email: emailKey,
        password: password,
      );
      final uid = credential.user!.uid;
      final batch = _db.batch();
      batch.set(_db.collection('users').doc(uid), {
        'name': name.trim(),
        'username': usernameKey,
        'email': emailKey,
        'role': role.name,
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
      batch.set(_db.collection('usernames').doc(usernameKey), {
        'email': emailKey,
        'uid': uid,
      });
      await batch.commit();
      await secondaryAuth.signOut();
      return UserModel(
        id: uid,
        name: name.trim(),
        username: usernameKey,
        email: emailKey,
        role: role,
      );
    } on StaffException {
      rethrow;
    } on FirebaseAuthException catch (error) {
      throw StaffException(_staffAuthMessage(error));
    } on FirebaseException catch (error) {
      await _rollback(credential, secondaryAuth);
      throw StaffException(firebaseMessage(error));
    }
  }

  Future<UserModel> setStaffActive(String id, bool active) async {
    try {
      final ref = _db.collection('users').doc(id);
      await ref.update({'isActive': active});
      final snapshot = await ref.get();
      final data = snapshot.data();
      if (data == null) throw const StaffException('Akun tidak ditemukan');
      return _toUser(snapshot.id, data);
    } on StaffException {
      rethrow;
    } on FirebaseException catch (error) {
      throw StaffException(firebaseMessage(error));
    }
  }
}