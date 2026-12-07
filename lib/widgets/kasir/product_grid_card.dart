import 'package:flutter/material.dart';

import '../../core/utils/currency_formatter.dart';
import '../../models/product_model.dart';
import '../common/stock_status_chip.dart';

class ProductGridCard extends StatelessWidget {
  final ProductModel product;
  final int qtyInCart;
  final VoidCallback onAdd;
  final VoidCallback? onRemove;

  const ProductGridCard({
    super.key,
    required this.product,
    required this.qtyInCart,
    required this.onAdd,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final soldOut = product.stock <= 0;
    final inCart = qtyInCart > 0;
    final canAdd = !soldOut && qtyInCart < product.stock;

    return Card(
      elevation: inCart ? 3 : 0,
      margin: EdgeInsets.zero,
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      shadowColor: scheme.primary.withValues(alpha: 0.3),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: inCart ? scheme.primary : scheme.outlineVariant,
          width: inCart ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onAdd,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 56,
                child: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.only(left: 14),
                      decoration: BoxDecoration(
                        color: soldOut
                            ? scheme.surfaceContainerHighest
                            : scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        product.icon,
                        size: 28,
                        color: soldOut ? scheme.outline : scheme.primary,
                      ),
                    ),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: StockStatusChip(stock: product.stock),
                      ),
                    ),
                    if (inCart)
                      Positioned(
                        right: 6,
                        bottom: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'x$qtyInCart',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.25,
                    fontWeight: FontWeight.w600,
                    color: soldOut ? scheme.outline : scheme.onSurface,
                  ),
                ),
              ),
              Text(
                rupiah(product.price),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: soldOut ? scheme.outline : scheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 36,
                child: inCart
                    ? Container(
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            _StepButton(
                              icon: Icons.remove,
                              color: scheme.primary,
                              onPressed: onRemove,
                            ),
                            Expanded(
                              child: Text(
                                '$qtyInCart',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            _StepButton(
                              icon: Icons.add,
                              color: canAdd ? scheme.primary : scheme.outline,
                              onPressed: onAdd,
                            ),
                          ],
                        ),
                      )
                    : FilledButton.tonal(
                        onPressed: soldOut ? null : onAdd,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 36),
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        child: Text(soldOut ? 'Habis' : 'Tambah'),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback? onPressed;

  const _StepButton({
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
      height: 36,
      child: IconButton(
        onPressed: onPressed,
        iconSize: 18,
        style: IconButton.styleFrom(
          minimumSize: const Size(36, 36),
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        icon: Icon(icon, color: color),
      ),
    );
  }
}