import 'package:flutter/material.dart';

import '../../core/utils/stock_status_helper.dart';
import '../../models/product_model.dart';
import '../common/stock_status_chip.dart';

class StockListTile extends StatelessWidget {
  static const int _referenceStock = 100;

  final ProductModel product;
  final bool hasPendingRestock;
  final VoidCallback onRestock;

  const StockListTile({
    super.key,
    required this.product,
    required this.hasPendingRestock,
    required this.onRestock,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final color = StockStatusHelper.color(context, product.stock);
    final progress = (product.stock / _referenceStock).clamp(0.0, 1.0);

    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: scheme.primaryContainer,
                  child: Icon(product.icon, color: scheme.primary),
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
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(product.category, style: textTheme.bodySmall),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${product.stock}',
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: color,
                      ),
                    ),
                    Text('unit', style: textTheme.bodySmall),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                color: color,
                backgroundColor: color.withValues(alpha: 0.12),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                StockStatusChip(stock: product.stock, showAmount: false),
                if (hasPendingRestock) ...[
                  const SizedBox(width: 8),
                  Icon(Icons.hourglass_top, size: 14, color: Colors.orange.shade800),
                  const SizedBox(width: 4),
                  Text(
                    'Restock pending',
                    style: textTheme.bodySmall?.copyWith(color: Colors.orange.shade800),
                  ),
                ],
                const Spacer(),
                TextButton.icon(
                  onPressed: onRestock,
                  icon: const Icon(Icons.add_box_outlined, size: 18),
                  label: const Text('Restock'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}