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

  const ProductModel({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.stock,
    required this.icon,
    this.minStock = defaultMinStock,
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
      );

  static const List<ProductModel> dummy = [
    ProductModel(id: 0, name: 'Indomie Goreng', category: 'Makanan', price: 3500, stock: 120, icon: Icons.ramen_dining),
    ProductModel(id: 1, name: 'Aqua 600 ml', category: 'Minuman', price: 4000, stock: 85, icon: Icons.water_drop),
    ProductModel(id: 2, name: 'Beras Premium 5 kg', category: 'Sembako', price: 68000, stock: 24, icon: Icons.rice_bowl),
    ProductModel(id: 3, name: 'Minyak Goreng 1 L', category: 'Sembako', price: 17500, stock: 6, icon: Icons.opacity),
    ProductModel(id: 4, name: 'Gula Pasir 1 kg', category: 'Sembako', price: 16000, stock: 40, icon: Icons.grain),
    ProductModel(id: 5, name: 'Kopi Kapal Api', category: 'Minuman', price: 4500, stock: 60, icon: Icons.coffee),
    ProductModel(id: 6, name: 'Susu UHT 1 L', category: 'Minuman', price: 18500, stock: 18, icon: Icons.local_drink),
    ProductModel(id: 7, name: 'Telur Ayam 1 kg', category: 'Sembako', price: 29000, stock: 0, icon: Icons.egg_alt),
    ProductModel(id: 8, name: 'Sabun Mandi', category: 'Rumah Tangga', price: 5500, stock: 32, icon: Icons.soap),
    ProductModel(id: 9, name: 'Deterjen 800 g', category: 'Rumah Tangga', price: 21000, stock: 14, icon: Icons.local_laundry_service),
    ProductModel(id: 10, name: 'Teh Botol 450 ml', category: 'Minuman', price: 5000, stock: 9, icon: Icons.emoji_food_beverage),
    ProductModel(id: 11, name: 'Roti Tawar', category: 'Makanan', price: 16500, stock: 11, icon: Icons.bakery_dining),
  ];
}