import 'package:flutter/material.dart';

enum StockStatus { available, low, empty }

class StockStatusHelper {
  static const int lowThreshold = 10;

  static const Color availableColor = Color(0xFF059669);
  static const Color lowColor = Color(0xFFEA580C);
  static const Color emptyColor = Color(0xFFDC2626);

  static StockStatus of(int stock) {
    if (stock <= 0) return StockStatus.empty;
    if (stock <= lowThreshold) return StockStatus.low;
    return StockStatus.available;
  }

  static String name(int stock) => switch (of(stock)) {
        StockStatus.available => 'Aman',
        StockStatus.low => 'Menipis',
        StockStatus.empty => 'Habis',
      };

  static String label(int stock) => switch (of(stock)) {
        StockStatus.available => 'Stok $stock',
        StockStatus.low => 'Menipis $stock',
        StockStatus.empty => 'Habis',
      };

  static Color color(BuildContext context, int stock) => switch (of(stock)) {
        StockStatus.available => availableColor,
        StockStatus.low => lowColor,
        StockStatus.empty => emptyColor,
      };
}