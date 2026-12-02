import 'package:flutter/material.dart';

import '../../core/utils/currency_formatter.dart';

class CartSummaryBar extends StatelessWidget {
  final int totalItems;
  final int total;
  final VoidCallback onOpenCart;

  const CartSummaryBar({
    super.key,
    required this.totalItems,
    required this.total,
    required this.onOpenCart,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Material(
      elevation: 8,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$totalItems item di keranjang', style: textTheme.bodySmall),
                  Text(
                    rupiah(total),
                    style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
              onPressed: onOpenCart,
              icon: const Icon(Icons.shopping_cart_checkout),
              label: const Text('Lihat Keranjang'),
            ),
          ],
        ),
      ),
    );
  }
}