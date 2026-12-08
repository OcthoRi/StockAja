import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/role_constants.dart';
import '../../providers/auth_provider.dart';
import 'add_product_sheet.dart';

class AddProductButton extends StatelessWidget {
  const AddProductButton({super.key});

  static bool isAllowed(UserRole? role) =>
      role == UserRole.gudang || role == UserRole.manager;

  @override
  Widget build(BuildContext context) {
    final role = context.select<AuthProvider, UserRole?>(
      (auth) => auth.user?.role,
    );
    if (!isAllowed(role)) return const SizedBox.shrink();

    return FloatingActionButton.extended(
      heroTag: null,
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      onPressed: () => showAddProductSheet(context),
      icon: const Icon(Icons.add),
      label: const Text(
        'Produk Baru',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }
}