import 'package:flutter/foundation.dart';

import '../core/constants/role_constants.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class StaffProvider extends ChangeNotifier {
  final AuthService _authService;

  List<UserModel> _staff = const [];
  bool _isLoading = false;
  bool _isSubmitting = false;

  StaffProvider({required AuthService authService}) : _authService = authService;

  List<UserModel> get staff => _staff;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;

  int get activeCount => _staff.where((user) => user.isActive).length;

  Future<void> load() async {
    if (_isLoading) return;
    _isLoading = true;
    notifyListeners();
    try {
      _staff = await _authService.fetchStaff();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<UserModel> create({
    required String name,
    required String username,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    _isSubmitting = true;
    notifyListeners();
    try {
      final user = await _authService.createStaff(
        name: name,
        username: username,
        email: email,
        password: password,
        role: role,
      );
      _staff = await _authService.fetchStaff();
      return user;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> setActive(String id, bool active) async {
    await _authService.setStaffActive(id, active);
    _staff = await _authService.fetchStaff();
    notifyListeners();
  }
}