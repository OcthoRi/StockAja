import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/currency_formatter.dart';

class PriceSummary extends StatelessWidget {
  final int subtotal;
  final int tax;
  final int total;

  const PriceSummary({
    super.key,
    required this.subtotal,
    required this.tax,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final percent = (AppConstants.taxRate * 100).round();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _PriceRow(label: 'Subtotal', value: rupiah(subtotal)),
        const SizedBox(height: 4),
        _PriceRow(label: 'PPN $percent%', value: rupiah(tax)),
        const Divider(height: 20),
        _PriceRow(label: 'Total', value: rupiah(total), bold: true),
      ],
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const _PriceRow({required this.label, required this.value, this.bold = false});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final style = bold
        ? textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)
        : textTheme.bodyMedium;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(value, style: style),
      ],
    );
  }
}