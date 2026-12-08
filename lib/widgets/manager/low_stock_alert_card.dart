import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/sku_helper.dart';
import '../../core/utils/stock_status_helper.dart';
import '../../models/product_model.dart';

class LowStockAlertCard extends StatelessWidget {
  static const int targetStock = 50;
  static const int maxVisible = 5;

  final List<ProductModel> products;
  final bool Function(int productId) hasPendingRestock;
  final VoidCallback onManage;

  const LowStockAlertCard({
    super.key,
    required this.products,
    required this.hasPendingRestock,
    required this.onManage,
  });

  @override
  Widget build(BuildContext context) {
    final critical = products
        .where((product) => product.stock <= StockStatusHelper.lowThreshold)
        .toList()
      ..sort((a, b) {
        final byStock = a.stock.compareTo(b.stock);
        return byStock != 0 ? byStock : a.name.compareTo(b.name);
      });
    final visible = critical.take(maxVisible).toList();
    final hidden = critical.length - visible.length;
    final hasCritical = critical.isNotEmpty;
    final headColor = hasCritical ? AppColors.danger : AppColors.success;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hasCritical
              ? AppColors.danger.withValues(alpha: 0.25)
              : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: headColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  hasCritical
                      ? Icons.notification_important_outlined
                      : Icons.verified_outlined,
                  color: headColor,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Prioritas Restock',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    Text(
                      'Barang yang perlu segera dipesan ulang',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              if (hasCritical)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${critical.length}',
                    style: const TextStyle(
                      color: AppColors.danger,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (!hasCritical)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                children: [
                  Icon(Icons.check_circle, color: AppColors.success),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Semua stok dalam kondisi aman. Tidak ada produk yang perlu dipesan ulang.',
                      style: TextStyle(fontSize: 13, color: AppColors.textDark),
                    ),
                  ),
                ],
              ),
            )
          else ...[
            for (final product in visible)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _AlertRow(
                  product: product,
                  pending: hasPendingRestock(product.id),
                ),
              ),
            if (hidden > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  '+$hidden produk lainnya',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onManage,
                icon: const Icon(Icons.assignment_outlined, size: 18),
                label: const Text('Kelola Restock'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  minimumSize: const Size(0, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AlertRow extends StatelessWidget {
  final ProductModel product;
  final bool pending;

  const _AlertRow({required this.product, required this.pending});

  @override
  Widget build(BuildContext context) {
    final empty = product.stock <= 0;
    final color = empty ? AppColors.danger : AppColors.warning;
    final suggested = math.max(10, LowStockAlertCard.targetStock - product.stock);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(product.icon, size: 22, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                Text(
                  '${SkuHelper.of(product)} • ${product.category}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _Tag(
                      icon: Icons.shopping_cart_outlined,
                      text: 'Saran pesan $suggested unit',
                      color: color,
                    ),
                    if (pending)
                      const _Tag(
                        icon: Icons.hourglass_top,
                        text: 'Sudah diajukan',
                        color: AppColors.primary,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                empty ? 'Habis' : '${product.stock}',
                style: TextStyle(
                  fontSize: empty ? 16 : 22,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              Text(
                empty ? 'stok 0' : 'unit',
                style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _Tag({required this.icon, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}