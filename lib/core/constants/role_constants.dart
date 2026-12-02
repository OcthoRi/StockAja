import 'package:flutter/material.dart';

class RoleConstants {
  static const String kasir = 'Kasir';
  static const String gudang = 'Gudang';
  static const String manager = 'Manager';
}

enum UserRole { kasir, gudang, manager }

extension UserRoleX on UserRole {
  String get label => switch (this) {
        UserRole.kasir => RoleConstants.kasir,
        UserRole.gudang => RoleConstants.gudang,
        UserRole.manager => RoleConstants.manager,
      };

  IconData get icon => switch (this) {
        UserRole.kasir => Icons.point_of_sale,
        UserRole.gudang => Icons.warehouse_outlined,
        UserRole.manager => Icons.insights_outlined,
      };
}