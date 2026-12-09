import 'package:flutter/material.dart';

import '../../core/utils/currency_formatter.dart';
import '../../models/cart_item_model.dart';
import '../common/product_image.dart';

class CartItemTile extends StatelessWidget {
  final CartItemModel item;
  final ValueChanged<int> onChangeQty;
  final VoidCallback onRemove;

  const CartItemTile({
    super.key,
    required this.item,
    required this.onChangeQty,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final compact = IconButton.styleFrom(
      visualDensity: VisualDensity.compact,
      minimumSize: const Size(32, 32),
      padding: EdgeInsets.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          ProductImage(
            imageAsset: item.product.imageAsset,
            icon: item.product.icon,
            height: 44,
            radius: 12,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  '${item.qty} x ${rupiah(item.product.price)}',
                  style: textTheme.bodySmall,
                ),
                Text(
                  rupiah(item.subtotal),
                  style: textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.primary,
                  ),
                ),
              ],
            ),
          ),
          IconButton.outlined(
            style: compact,
            onPressed: () => onChangeQty(-1),
            icon: const Icon(Icons.remove, size: 18),
          ),
          SizedBox(
            width: 30,
            child: Text(
              '${item.qty}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          IconButton.filledTonal(
            style: compact,
            onPressed: item.qty < item.product.stock ? () => onChangeQty(1) : null,
            icon: const Icon(Icons.add, size: 18),
          ),
          const SizedBox(width: 4),
          IconButton(
            style: compact,
            tooltip: 'Hapus',
            onPressed: onRemove,
            icon: Icon(Icons.delete_outline, size: 20, color: scheme.error),
          ),
        ],
      ),
    );
  }
}