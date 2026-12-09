import 'package:flutter/material.dart';

import '../models/product_model.dart';

class StockException implements Exception {
  final String message;

  const StockException(this.message);
}

class ProductException implements Exception {
  final String message;

  const ProductException(this.message);
}

class ProductService {
  final List<ProductModel> _products = List<ProductModel>.of(ProductModel.dummy);

  Future<List<ProductModel>> fetchProducts() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return List<ProductModel>.unmodifiable(_products);
  }

  Future<List<ProductModel>> reduceStock(Map<int, int> quantities) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    for (final entry in quantities.entries) {
      final index = _products.indexWhere((product) => product.id == entry.key);
      if (index == -1) {
        throw const StockException('Produk tidak ditemukan');
      }
      final product = _products[index];
      if (entry.value > product.stock) {
        throw StockException(
          'Stok ${product.name} tidak mencukupi (tersisa ${product.stock})',
        );
      }
    }
    for (final entry in quantities.entries) {
      final index = _products.indexWhere((product) => product.id == entry.key);
      final product = _products[index];
      _products[index] = product.copyWith(stock: product.stock - entry.value);
    }
    return List<ProductModel>.unmodifiable(_products);
  }

  Future<List<ProductModel>> increaseStock(Map<int, int> quantities) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    for (final entry in quantities.entries) {
      final index = _products.indexWhere((product) => product.id == entry.key);
      if (index == -1) {
        throw const StockException('Produk tidak ditemukan');
      }
      final product = _products[index];
      _products[index] = product.copyWith(stock: product.stock + entry.value);
    }
    return List<ProductModel>.unmodifiable(_products);
  }

  Future<List<ProductModel>> addProduct({
    required String name,
    required String category,
    required int price,
    required int stock,
    required int minStock,
    required IconData icon,
    String? imageAsset,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final key = ProductModel.nameKey(name);
    final duplicate = _products.any(
      (product) => ProductModel.nameKey(product.name) == key,
    );
    if (duplicate) {
      throw ProductException('Produk "$name" sudah ada');
    }
    final nextId = _products.fold<int>(
          -1,
          (maxId, product) => product.id > maxId ? product.id : maxId,
        ) +
        1;
    _products.add(
      ProductModel(
        id: nextId,
        name: name,
        category: category,
        price: price,
        stock: stock,
        minStock: minStock,
        icon: icon,
        imageAsset: imageAsset,
      ),
    );
    return List<ProductModel>.unmodifiable(_products);
  }
}