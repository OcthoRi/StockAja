import '../core/constants/app_constants.dart';
import '../core/constants/role_constants.dart';
import '../models/user_model.dart';

class AuthException implements Exception {
  final String message;

  const AuthException(this.message);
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

  static const List<_MockAccount> _accounts = [
    _MockAccount(
      user: UserModel(
        id: 'u-001',
        name: 'Budi Santoso',
        username: 'kasir',
        email: 'kasir@stockaja.com',
        role: UserRole.kasir,
      ),
      password: 'kasir123',
    ),
    _MockAccount(
      user: UserModel(
        id: 'u-002',
        name: 'Siti Rahma',
        username: 'gudang',
        email: 'gudang@stockaja.com',
        role: UserRole.gudang,
      ),
      password: 'gudang123',
    ),
    _MockAccount(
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
      if (matchIdentity && account.password == password) {
        return AuthResult(
          token: '$_tokenPrefix${account.user.id}',
          user: account.user,
        );
      }
    }
    throw const AuthException('Email/username atau password salah');
  }

  Future<UserModel?> validateToken(String token) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!token.startsWith(_tokenPrefix)) return null;
    final id = token.substring(_tokenPrefix.length);
    for (final account in _accounts) {
      if (account.user.id == id) return account.user;
    }
    return null;
  }
}