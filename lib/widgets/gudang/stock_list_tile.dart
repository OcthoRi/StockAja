import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/sku_helper.dart';
import '../../core/utils/stock_status_helper.dart';
import '../../models/product_model.dart';
import '../common/stock_status_chip.dart';

class StockListTile extends StatelessWidget {
  static const int referenceStock = 100;

  final ProductModel product;
  final bool hasPendingRestock;

  const StockListTile({
    super.key,
    required this.product,
    required this.hasPendingRestock,
  });

  @override
  Widget build(BuildContext context) {
    final status = StockStatusHelper.of(product.stock);
    final color = StockStatusHelper.color(context, product.stock);
    final urgent = status != StockStatus.available;
    final progress = product.stock <= 0
        ? 0.0
        : (product.stock / referenceStock).clamp(0.04, 1.0).toDouble();

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: urgent ? color.withValues(alpha: 0.35) : AppColors.border,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(product.icon, color: color),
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
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${SkuHelper.of(product)} • ${product.category}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${product.stock}',
                      style: TextStyle(
                        fontSize: 24,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                        color: color,
                      ),
                    ),
                    const Text(
                      'unit',
                      style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                color: color,
                backgroundColor: color.withValues(alpha: 0.12),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                StockStatusChip(stock: product.stock, showAmount: false),
                if (hasPendingRestock) ...[
                  const SizedBox(width: 10),
                  const Icon(
                    Icons.hourglass_top,
                    size: 14,
                    color: StockStatusHelper.lowColor,
                  ),
                  const SizedBox(width: 4),
                  const Flexible(
                    child: Text(
                      'Restock pending',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: StockStatusHelper.lowColor,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}