import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/product_icons.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';

class ProductProvider extends ChangeNotifier {
  final ProductService _productService;

  List<ProductModel> _products = const [];
  bool _isLoading = false;

  ProductProvider({required ProductService productService})
      : _productService = productService;

  List<ProductModel> get products => _products;
  bool get isLoading => _isLoading;

  ProductModel? findById(int id) {
    for (final product in _products) {
      if (product.id == id) return product;
    }
    return null;
  }

  bool isNameTaken(String name) {
    final key = ProductModel.nameKey(name);
    if (key.isEmpty) return false;
    return _products.any((product) => ProductModel.nameKey(product.name) == key);
  }

  Future<void> loadProducts() async {
    if (_isLoading) return;
    _isLoading = true;
    notifyListeners();
    try {
      _products = await _productService.fetchProducts();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> reduceStock(Map<int, int> quantities) async {
    _products = await _productService.reduceStock(quantities);
    notifyListeners();
  }

  Future<void> increaseStock(Map<int, int> quantities) async {
    _products = await _productService.increaseStock(quantities);
    notifyListeners();
  }

  Future<ProductModel> addProduct({
    required String name,
    required String category,
    required int price,
    required int stock,
    int minStock = ProductModel.defaultMinStock,
    IconData? icon,
    String? imageAsset,
  }) async {
    final cleanName = ProductModel.cleanName(name);
    if (cleanName.isEmpty) {
      throw const ProductException('Nama produk wajib diisi');
    }
    final validCategory = category != AppConstants.allCategories &&
        AppConstants.productCategories.contains(category);
    if (!validCategory) {
      throw const ProductException('Kategori produk tidak valid');
    }
    if (price <= 0) {
      throw const ProductException('Harga jual harus lebih dari 0');
    }
    if (stock < 0) {
      throw const ProductException('Stok awal tidak boleh negatif');
    }
    if (minStock < 0) {
      throw const ProductException('Batas minimum stok tidak boleh negatif');
    }
    if (isNameTaken(cleanName)) {
      throw ProductException('Produk "$cleanName" sudah ada');
    }

    final cleanImage = (imageAsset == null || imageAsset.trim().isEmpty)
        ? null
        : imageAsset.trim();

    final updated = await _productService.addProduct(
      name: cleanName,
      category: category,
      price: price,
      stock: stock,
      minStock: minStock,
      icon: icon ?? ProductIcons.defaultFor(category),
      imageAsset: cleanImage,
    );
    _products = updated;
    notifyListeners();
    return updated.last;
  }
}