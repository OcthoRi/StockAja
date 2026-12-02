import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/snackbar_helper.dart';
import '../../providers/pos_provider.dart';
import '../../providers/product_provider.dart';
import '../../widgets/common/empty_state_view.dart';
import '../../widgets/kasir/cart_panel.dart';
import '../../widgets/kasir/cart_summary_bar.dart';
import '../../widgets/kasir/product_grid_card.dart';
import 'cart_checkout_screen.dart';

class PosScreen extends StatelessWidget {
  const PosScreen({super.key});

  void _openCheckout(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const CartCheckoutScreen()),
    );
  }

  Widget _buildCatalog(BuildContext context) {
    final pos = context.watch<PosProvider>();
    final productProvider = context.watch<ProductProvider>();
    final products = pos.visibleProducts;

    Widget content;
    if (productProvider.isLoading && productProvider.products.isEmpty) {
      content = const Center(child: CircularProgressIndicator());
    } else if (products.isEmpty) {
      content = const EmptyStateView(
        icon: Icons.search_off,
        message: 'Produk tidak ditemukan',
      );
    } else {
      content = GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 200,
          mainAxisExtent: 184,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          return ProductGridCard(
            product: product,
            qtyInCart: pos.qtyInCart(product.id),
            onAdd: () {
              final message = pos.changeQuantity(product.id, 1);
              if (message != null) showSnack(context, message);
            },
          );
        },
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            onChanged: pos.setQuery,
            decoration: InputDecoration(
              hintText: 'Cari produk atau scan barcode',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                onPressed: () {},
                icon: const Icon(Icons.qr_code_scanner),
              ),
              fillColor: Colors.white,
            ),
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: AppConstants.productCategories.length,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final name = AppConstants.productCategories[index];
              return ChoiceChip(
                label: Text(name),
                selected: pos.selectedCategory == name,
                onSelected: (_) => pos.setCategory(name),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Expanded(child: content),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pos = context.watch<PosProvider>();

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= AppConstants.wideBreakpoint;
        if (wide) {
          return Row(
            children: [
              Expanded(child: _buildCatalog(context)),
              SizedBox(
                width: 380,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 16, 16, 16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: CartPanel(onCheckout: () => _openCheckout(context)),
                  ),
                ),
              ),
            ],
          );
        }
        return Column(
          children: [
            Expanded(child: _buildCatalog(context)),
            if (!pos.isCartEmpty)
              CartSummaryBar(
                totalItems: pos.totalItems,
                total: pos.total,
                onOpenCart: () => _openCheckout(context),
              ),
          ],
        );
      },
    );
  }
}