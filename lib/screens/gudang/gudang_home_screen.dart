import 'package:flutter/material.dart';

import '../../core/constants/role_constants.dart';
import '../../widgets/common/role_home_placeholder.dart';

class GudangHomeScreen extends StatelessWidget {
  const GudangHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const RoleHomePlaceholder(
      role: UserRole.gudang,
      features: [
        'Monitoring stok: Aman, Menipis, Habis',
        'Form pengajuan restock',
        'Status restock: Pending, Approved, Rejected',
        'Pencatatan barang masuk',
      ],
    );
  }
}