import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/stock_status_helper.dart';
import '../../models/product_model.dart';

class StockDistributionCard extends StatelessWidget {
  final List<ProductModel> products;

  const StockDistributionCard({super.key, required this.products});

  int _count(StockStatus status) => products
      .where((product) => StockStatusHelper.of(product.stock) == status)
      .length;

  @override
  Widget build(BuildContext context) {
    final total = products.length;
    final available = _count(StockStatus.available);
    final low = _count(StockStatus.low);
    final empty = _count(StockStatus.empty);

    final categories = AppConstants.productCategories
        .where((category) => category != AppConstants.allCategories)
        .toList();
    final units = <String, int>{
      for (final category in categories)
        category: products
            .where((product) => product.category == category)
            .fold<int>(0, (sum, product) => sum + product.stock),
    };
    final maxUnits = units.values.fold<int>(0, (maxValue, value) {
      return value > maxValue ? value : maxValue;
    });

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Distribusi Stok',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              Text(
                '$total produk',
                style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (total > 0)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                height: 14,
                child: Row(
                  children: [
                    if (available > 0)
                      Expanded(
                        flex: available,
                        child: const ColoredBox(color: StockStatusHelper.availableColor),
                      ),
                    if (low > 0)
                      Expanded(
                        flex: low,
                        child: const ColoredBox(color: StockStatusHelper.lowColor),
                      ),
                    if (empty > 0)
                      Expanded(
                        flex: empty,
                        child: const ColoredBox(color: StockStatusHelper.emptyColor),
                      ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              _LegendItem(
                color: StockStatusHelper.availableColor,
                label: 'Aman',
                count: available,
                total: total,
              ),
              _LegendItem(
                color: StockStatusHelper.lowColor,
                label: 'Menipis',
                count: low,
                total: total,
              ),
              _LegendItem(
                color: StockStatusHelper.emptyColor,
                label: 'Habis',
                count: empty,
                total: total,
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1, color: AppColors.border),
          ),
          const Text(
            'Unit stok per kategori',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 10),
          for (final category in categories)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  SizedBox(
                    width: 96,
                    child: Text(
                      category,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: maxUnits == 0 ? 0 : units[category]! / maxUnits,
                        minHeight: 8,
                        color: AppColors.primary,
                        backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 48,
                    child: Text(
                      thousands(units[category]!),
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final int count;
  final int total;

  const _LegendItem({
    required this.color,
    required this.label,
    required this.count,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final percent = total == 0 ? 0 : (count * 100 / total).round();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          '$label $count ($percent%)',
          style: const TextStyle(fontSize: 12.5, color: AppColors.textDark),
        ),
      ],
    );
  }
}