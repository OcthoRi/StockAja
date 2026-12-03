import '../core/constants/app_constants.dart';
import '../core/constants/role_constants.dart';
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

class _MockAccount {
  final UserModel user;
  final String password;

  const _MockAccount({required this.user, required this.password});
}

class AuthService {
  static const String _tokenPrefix = 'mock-token-';

  final List<_MockAccount> _accounts = [
    const _MockAccount(
      user: UserModel(
        id: 'u-001',
        name: 'Budi Santoso',
        username: 'kasir',
        email: 'kasir@stockaja.com',
        role: UserRole.kasir,
      ),
      password: 'kasir123',
    ),
    const _MockAccount(
      user: UserModel(
        id: 'u-002',
        name: 'Siti Rahma',
        username: 'gudang',
        email: 'gudang@stockaja.com',
        role: UserRole.gudang,
      ),
      password: 'gudang123',
    ),
    const _MockAccount(
      user: UserModel(
        id: 'u-003',
        name: 'Andi Pratama',
        username: 'manager',
        email: 'manager@stockaja.com',
        role: UserRole.manager,
      ),
      password: 'manager123',
    ),
  ];

  static const List<DemoAccount> demoAccounts = [
    DemoAccount(role: UserRole.kasir, identifier: 'kasir@stockaja.com', password: 'kasir123'),
    DemoAccount(role: UserRole.gudang, identifier: 'gudang@stockaja.com', password: 'gudang123'),
    DemoAccount(role: UserRole.manager, identifier: 'manager@stockaja.com', password: 'manager123'),
  ];

  Future<AuthResult> login(String identifier, String password) async {
    await Future<void>.delayed(AppConstants.mockLatency);
    final key = identifier.trim().toLowerCase();
    for (final account in _accounts) {
      final matchIdentity = account.user.email.toLowerCase() == key ||
          account.user.username.toLowerCase() == key;
      if (!matchIdentity || account.password != password) continue;
      if (!account.user.isActive) {
        throw const AuthException('Akun dinonaktifkan. Hubungi Manager');
      }
      return AuthResult(
        token: '$_tokenPrefix${account.user.id}',
        user: account.user,
      );
    }
    throw const AuthException('Email/username atau password salah');
  }

  Future<UserModel?> validateToken(String token) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!token.startsWith(_tokenPrefix)) return null;
    final id = token.substring(_tokenPrefix.length);
    for (final account in _accounts) {
      if (account.user.id == id) {
        return account.user.isActive ? account.user : null;
      }
    }
    return null;
  }

  Future<List<UserModel>> fetchStaff() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return List<UserModel>.unmodifiable(_accounts.map((account) => account.user));
  }

  Future<UserModel> createStaff({
    required String name,
    required String username,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final usernameKey = username.trim().toLowerCase();
    final emailKey = email.trim().toLowerCase();
    for (final account in _accounts) {
      if (account.user.username.toLowerCase() == usernameKey) {
        throw const StaffException('Username sudah digunakan');
      }
      if (account.user.email.toLowerCase() == emailKey) {
        throw const StaffException('Email sudah terdaftar');
      }
    }
    final user = UserModel(
      id: 'u-${(_accounts.length + 1).toString().padLeft(3, '0')}',
      name: name.trim(),
      username: usernameKey,
      email: emailKey,
      role: role,
    );
    _accounts.add(_MockAccount(user: user, password: password));
    return user;
  }

  Future<UserModel> setStaffActive(String id, bool active) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final index = _accounts.indexWhere((account) => account.user.id == id);
    if (index == -1) {
      throw const StaffException('Akun tidak ditemukan');
    }
    final current = _accounts[index];
    final updated = current.user.copyWith(isActive: active);
    _accounts[index] = _MockAccount(user: updated, password: current.password);
    return updated;
  }
}