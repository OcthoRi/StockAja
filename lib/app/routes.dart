import 'package:flutter/material.dart';

import '../core/constants/role_constants.dart';
import '../screens/auth/login_screen.dart';
import '../screens/gudang/gudang_home_screen.dart';
import '../screens/kasir/kasir_home_screen.dart';
import '../screens/manager/manager_home_screen.dart';
import '../screens/splash/splash_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String kasirHome = '/kasir';
  static const String gudangHome = '/gudang';
  static const String managerHome = '/manager';

  static String homeFor(UserRole role) => switch (role) {
        UserRole.kasir => kasirHome,
        UserRole.gudang => gudangHome,
        UserRole.manager => managerHome,
      };

  static Map<String, WidgetBuilder> get table => {
        splash: (context) => const SplashScreen(),
        login: (context) => const LoginScreen(),
        kasirHome: (context) => const KasirHomeScreen(),
        gudangHome: (context) => const GudangHomeScreen(),
        managerHome: (context) => const ManagerHomeScreen(),
      };
}