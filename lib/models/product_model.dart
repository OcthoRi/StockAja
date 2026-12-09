import 'package:flutter/material.dart';

class ProductModel {
  static const int defaultMinStock = 5;

  final int id;
  final String name;
  final String category;
  final int price;
  final int stock;
  final int minStock;
  final IconData icon;
  final String? imageAsset;

  const ProductModel({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.stock,
    required this.icon,
    this.minStock = defaultMinStock,
    this.imageAsset,
  });

  static String cleanName(String name) =>
      name.trim().replaceAll(RegExp(r'\s+'), ' ');

  static String nameKey(String name) => cleanName(name).toLowerCase();

  ProductModel copyWith({int? stock}) => ProductModel(
        id: id,
        name: name,
        category: category,
        price: price,
        stock: stock ?? this.stock,
        minStock: minStock,
        icon: icon,
        imageAsset: imageAsset,
      );

  static const List<ProductModel> dummy = [
    ProductModel(id: 0, name: 'Indomie Goreng', category: 'Makanan', price: 3500, stock: 120, icon: Icons.ramen_dining,imageAsset: 'assets/images/products/indomie_goreng.png',),
    ProductModel(id: 1, name: 'Air 600 ml', category: 'Minuman', price: 4000, stock: 85, icon: Icons.water_drop,imageAsset: 'assets/images/products/air_600ml.png',),
    ProductModel(id: 2, name: 'Beras Premium 5 kg', category: 'Sembako', price: 68000, stock: 24, icon: Icons.rice_bowl,imageAsset: 'assets/images/products/beras_premium_5kg.png',),
    ProductModel(id: 3, name: 'Minyak Goreng 1 L', category: 'Sembako', price: 17500, stock: 6, icon: Icons.opacity,imageAsset: 'assets/images/products/minyak_goreng_1l.png',),
    ProductModel(id: 4, name: 'Gula Pasir 1 kg', category: 'Sembako', price: 16000, stock: 40, icon: Icons.grain,imageAsset: 'assets/images/products/gula_pasir_1kg.png',),
    ProductModel(id: 5, name: 'Kopi Hitam ', category: 'Minuman', price: 4500, stock: 60, icon: Icons.coffee, imageAsset: 'assets/images/products/kopi_hitam.png',),
    ProductModel(id: 6, name: 'Susu UHT 1 L', category: 'Minuman', price: 18500, stock: 18, icon: Icons.local_drink, imageAsset: 'assets/images/products/susu_uht_1l.png',),
    ProductModel(id: 7, name: 'Telur Ayam 1 kg', category: 'Sembako', price: 29000, stock: 0, icon: Icons.egg_alt,imageAsset: 'assets/images/products/telur_ayam_1kg.png',),
    ProductModel(id: 8, name: 'Sabun Mandi', category: 'Rumah Tangga', price: 5500, stock: 32, icon: Icons.soap, imageAsset: 'assets/images/products/sabun_mandi.png',),
    ProductModel(id: 9, name: 'Deterjen 800 g', category: 'Rumah Tangga', price: 21000, stock: 14, icon: Icons.local_laundry_service,imageAsset: 'assets/images/products/deterjen_800g.png',),
    ProductModel(id: 10, name: 'Minuman Teh 450 ml', category: 'Minuman', price: 5000, stock: 9, icon: Icons.emoji_food_beverage, imageAsset: 'assets/images/products/minuman_teh_450ml.png',),
    ProductModel(id: 11, name: 'Roti Tawar', category: 'Makanan', price: 16500, stock: 11, icon: Icons.bakery_dining, imageAsset: 'assets/images/products/roti_tawar.png',),
  ];
}