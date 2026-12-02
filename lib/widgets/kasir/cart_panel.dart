import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/snackbar_helper.dart';
import '../../providers/pos_provider.dart';
import '../common/empty_state_view.dart';
import 'cart_item_tile.dart';
import 'price_summary.dart';

class CartPanel extends StatelessWidget {
  final VoidCallback onCheckout;

  const CartPanel({super.key, required this.onCheckout});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final pos = context.watch<PosProvider>();
    final items = pos.cartItems;

    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 8, 4),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Keranjang',
                        style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text('${pos.totalItems} item', style: textTheme.bodySmall),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: items.isEmpty ? null : pos.clearCart,
                  icon: const Icon(Icons.delete_sweep_outlined),
                  label: const Text('Kosongkan'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: items.isEmpty
                ? const EmptyStateView(
                    icon: Icons.shopping_cart_outlined,
                    message: 'Belum ada produk dipilih',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: items.length,
                    separatorBuilder: (context, index) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return CartItemTile(
                        item: item,
                        onChangeQty: (delta) {
                          final message = pos.changeQuantity(item.product.id, delta);
                          if (message != null) showSnack(context, message);
                        },
                        onRemove: () => pos.removeItem(item.product.id),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              border: Border(top: BorderSide(color: scheme.outlineVariant)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PriceSummary(
                  subtotal: pos.subtotal,
                  tax: pos.tax,
                  total: pos.total,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: items.isEmpty ? null : onCheckout,
                    icon: const Icon(Icons.shopping_cart_checkout),
                    label: const Text('Checkout'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}