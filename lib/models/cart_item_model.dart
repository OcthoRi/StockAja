import 'product_model.dart';

class CartItemModel {
  final ProductModel product;
  final int qty;

  const CartItemModel({required this.product, required this.qty});

  int get subtotal => product.price * qty;
}