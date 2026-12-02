import 'package:flutter/material.dart';
import '../../core/utils/currency_formatter.dart';
import '../../models/product_model.dart';
import '../common/stock_status_chip.dart';

class ProductGridCard extends StatelessWidget {
  final ProductModel product;
  final int qtyInCart;
  final VoidCallback onAdd;

  const ProductGridCard({
    super.key,
    required this.product,
    required this.qtyInCart,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final soldOut = product.stock <= 0;

    return Opacity(
      opacity: soldOut ? 0.55 : 1,
      child: Card(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onAdd,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: scheme.primaryContainer,
                      child: Icon(product.icon, color: scheme.primary),
                    ),
                    StockStatusChip(stock: product.stock),
                  ],
                ),
                const Spacer(),
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        rupiah(product.price),
                        style: TextStyle(
                          color: scheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (qtyInCart > 0)
                      CircleAvatar(
                        radius: 11,
                        backgroundColor: scheme.primary,
                        child: Text(
                          '$qtyInCart',
                          style: const TextStyle(color: Colors.white, fontSize: 11),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}