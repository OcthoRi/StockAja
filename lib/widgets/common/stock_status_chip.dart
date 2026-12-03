import 'package:flutter/material.dart';

import '../../core/utils/stock_status_helper.dart';

class StockStatusChip extends StatelessWidget {
  final int stock;
  final bool showAmount;

  const StockStatusChip({
    super.key,
    required this.stock,
    this.showAmount = true,
  });

  @override
  Widget build(BuildContext context) {
    final color = StockStatusHelper.color(context, stock);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        showAmount ? StockStatusHelper.label(stock) : StockStatusHelper.name(stock),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}