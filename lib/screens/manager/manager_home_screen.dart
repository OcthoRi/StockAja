import 'package:flutter/material.dart';

import '../../core/constants/role_constants.dart';
import '../../widgets/common/role_home_placeholder.dart';

class ManagerHomeScreen extends StatelessWidget {
  const ManagerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const RoleHomePlaceholder(
      role: UserRole.manager,
      features: [
        'Persetujuan dan penolakan restock',
        'Validasi laporan keuangan harian',
        'Grafik pendapatan mingguan dan produk terlaris',
        'Manajemen akun staf',
      ],
    );
  }
}