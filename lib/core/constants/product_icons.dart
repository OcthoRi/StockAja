import 'package:flutter/material.dart';

class ProductIconPreset {
  final String label;
  final IconData icon;

  const ProductIconPreset(this.label, this.icon);
}

class ProductIcons {
  static const IconData fallback = Icons.inventory_2_outlined;

  static const Map<String, IconData> registry = {
    'ramen_dining': Icons.ramen_dining,
    'bakery_dining': Icons.bakery_dining,
    'fastfood': Icons.fastfood,
    'cookie': Icons.cookie,
    'local_drink': Icons.local_drink,
    'water_drop': Icons.water_drop,
    'coffee': Icons.coffee,
    'emoji_food_beverage': Icons.emoji_food_beverage,
    'rice_bowl': Icons.rice_bowl,
    'egg_alt': Icons.egg_alt,
    'opacity': Icons.opacity,
    'grain': Icons.grain,
    'soap': Icons.soap,
    'local_laundry_service': Icons.local_laundry_service,
    'cleaning_services': Icons.cleaning_services,
    'inventory_2': Icons.inventory_2_outlined,
    'restaurant': Icons.restaurant,
    'shopping_basket': Icons.shopping_basket,
  };

  static const Map<String, IconData> categoryDefaults = {
    'Makanan': Icons.restaurant,
    'Minuman': Icons.local_drink,
    'Sembako': Icons.shopping_basket,
    'Rumah Tangga': Icons.cleaning_services,
  };

  static IconData defaultFor(String? category) =>
      categoryDefaults[category] ?? fallback;

  static IconData fromKey(String? key) => registry[key] ?? fallback;

  static String keyOf(IconData icon) {
    for (final entry in registry.entries) {
      if (entry.value == icon) return entry.key;
    }
    return 'inventory_2';
  }

  static const List<ProductIconPreset> presets = [
    ProductIconPreset('Mi', Icons.ramen_dining),
    ProductIconPreset('Roti', Icons.bakery_dining),
    ProductIconPreset('Camilan', Icons.fastfood),
    ProductIconPreset('Kue', Icons.cookie),
    ProductIconPreset('Minuman', Icons.local_drink),
    ProductIconPreset('Air', Icons.water_drop),
    ProductIconPreset('Kopi', Icons.coffee),
    ProductIconPreset('Teh', Icons.emoji_food_beverage),
    ProductIconPreset('Beras', Icons.rice_bowl),
    ProductIconPreset('Telur', Icons.egg_alt),
    ProductIconPreset('Minyak', Icons.opacity),
    ProductIconPreset('Bumbu', Icons.grain),
    ProductIconPreset('Sabun', Icons.soap),
    ProductIconPreset('Deterjen', Icons.local_laundry_service),
    ProductIconPreset('Pembersih', Icons.cleaning_services),
    ProductIconPreset('Umum', Icons.inventory_2_outlined),
  ];
}