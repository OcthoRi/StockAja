import '../models/product_model.dart';

class StockException implements Exception {
  final String message;

  const StockException(this.message);
}

class ProductService {
  final List<ProductModel> _products = List<ProductModel>.of(ProductModel.dummy);

  Future<List<ProductModel>> fetchProducts() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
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
}