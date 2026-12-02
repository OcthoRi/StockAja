import 'package:flutter/material.dart';

import '../../core/constants/role_constants.dart';
import '../../widgets/common/role_home_placeholder.dart';

class KasirHomeScreen extends StatelessWidget {
  const KasirHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const RoleHomePlaceholder(
      role: UserRole.kasir,
      features: [
        'Katalog produk dengan pencarian dan filter kategori',
        'Keranjang belanja dan total real-time',
        'Checkout dan pembayaran',
        'Struk dan riwayat transaksi',
      ],
    );
  }
}