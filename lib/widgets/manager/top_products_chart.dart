import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../models/daily_report_model.dart';

class TopProductsChart extends StatelessWidget {
  static const List<Color> _palette = [
    Color(0xFF165EAC),
    Color(0xFF2E9E6B),
    Color(0xFFF2A33A),
    Color(0xFF8E6CCB),
    Color(0xFFE2574C),
  ];

  final List<TopProductModel> products;

  const TopProductsChart({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return const SizedBox(
        height: 120,
        child: Center(child: Text('Belum ada data penjualan')),
      );
    }

    final textTheme = Theme.of(context).textTheme;
    final total = products.fold<int>(0, (sum, product) => sum + product.qty);

    return Column(
      children: [
        SizedBox(
          height: 200,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 46,
              sections: [
                for (var i = 0; i < products.length; i++)
                  PieChartSectionData(
                    value: products[i].qty.toDouble(),
                    color: _palette[i % _palette.length],
                    radius: 52,
                    title: '${(products[i].qty / total * 100).round()}%',
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < products.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: _palette[i % _palette.length],
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    products[i].name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  '${products[i].qty} terjual',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
      ],
    );
  }
}