import '../../models/product_model.dart';

class SkuHelper {
  static String of(ProductModel product) {
    final prefix = switch (product.category) {
      'Makanan' => 'MKN',
      'Minuman' => 'MNM',
      'Sembako' => 'SMB',
      'Rumah Tangga' => 'RMT',
      _ => 'GEN',
    };
    return 'SKA-$prefix-${(product.id + 1).toString().padLeft(3, '0')}';
  }
}