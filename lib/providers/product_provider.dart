import 'package:flutter/foundation.dart';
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

  Future<void> increaseStock(Map<int, int> quantities) async {
    _products = await _productService.increaseStock(quantities);
    notifyListeners();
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
}