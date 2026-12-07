import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/snackbar_helper.dart';
import '../../core/utils/stock_status_helper.dart';
import '../../models/product_model.dart';
import '../../providers/pos_provider.dart';
import '../../providers/product_provider.dart';
import '../../widgets/kasir/cart_panel.dart';
import '../../widgets/kasir/cart_summary_bar.dart';
import '../../widgets/kasir/product_grid_card.dart';
import 'cart_checkout_screen.dart';

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    searchController.text = context.read<PosProvider>().query;
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void openCheckout() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const CartCheckoutScreen()),
    );
  }

  void changeQty(int productId, int delta, double snackOffset) {
    final message = context.read<PosProvider>().changeQuantity(productId, delta);
    if (message != null) {
      showSnack(
        context,
        message,
        type: SnackType.warning,
        bottomOffset: snackOffset,
      );
    }
  }

  void resetFilters() {
    final pos = context.read<PosProvider>();
    searchController.clear();
    pos.setQuery('');
    pos.setCategory(AppConstants.allCategories);
  }

  Widget buildSearchBar(PosProvider pos, double snackOffset) {
    final scheme = Theme.of(context).colorScheme;

    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return TextField(
      controller: searchController,
      onChanged: pos.setQuery,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Cari produk atau scan barcode',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: pos.query.isEmpty
            ? IconButton(
                tooltip: 'Scan barcode',
                onPressed: () => showSnack(
                  context,
                  'Pemindai barcode belum tersedia di versi demo',
                  bottomOffset: snackOffset,
                ),
                icon: const Icon(Icons.qr_code_scanner),
              )
            : IconButton(
                tooltip: 'Hapus pencarian',
                onPressed: () {
                  searchController.clear();
                  pos.setQuery('');
                },
                icon: const Icon(Icons.close),
              ),
        filled: true,
        fillColor: Colors.white,
        border: border(scheme.outlineVariant),
        enabledBorder: border(scheme.outlineVariant),
        focusedBorder: border(scheme.primary, 1.8),
      ),
    );
  }

  Widget buildCategoryChips(PosProvider pos) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: AppConstants.productCategories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final name = AppConstants.productCategories[index];
          final selected = pos.selectedCategory == name;
          return ChoiceChip(
            label: Text(name),
            selected: selected,
            showCheckmark: false,
            onSelected: (_) => pos.setCategory(name),
            selectedColor: scheme.primary,
            backgroundColor: Colors.white,
            side: BorderSide(
              color: selected ? scheme.primary : scheme.outlineVariant,
            ),
            shape: const StadiumBorder(),
            labelStyle: TextStyle(
              color: selected ? Colors.white : scheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          );
        },
      ),
    );
  }

  Widget buildLegend(int count) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Text(
          '$count produk',
          style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: 12,
            runSpacing: 4,
            children: [
              _LegendDot(color: StockStatusHelper.availableColor, label: 'Aman'),
              _LegendDot(color: StockStatusHelper.lowColor, label: 'Menipis'),
              _LegendDot(color: StockStatusHelper.emptyColor, label: 'Habis'),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildEmpty() {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 48, color: scheme.outline),
            const SizedBox(height: 12),
            Text(
              'Produk tidak ditemukan',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Coba kata kunci lain atau ubah kategori',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: resetFilters,
              child: const Text('Reset filter'),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildGrid({
    required List<ProductModel> products,
    required double width,
    required PosProvider pos,
    required ProductProvider productProvider,
    required double bottomPadding,
    required double snackOffset,
    required bool shrink,
  }) {
    final columns = (width / 180).floor().clamp(2, 6).toInt();
    final grid = GridView.builder(
      shrinkWrap: shrink,
      physics: shrink
          ? const NeverScrollableScrollPhysics()
          : const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16, 4, 16, bottomPadding),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisExtent: 208,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return ProductGridCard(
          product: product,
          qtyInCart: pos.qtyInCart(product.id),
          onAdd: () => changeQty(product.id, 1, snackOffset),
          onRemove: () => changeQty(product.id, -1, snackOffset),
        );
      },
    );
    if (shrink) return grid;
    return RefreshIndicator(
      onRefresh: productProvider.loadProducts,
      child: grid,
    );
  }

  Widget buildCatalog(
    PosProvider pos,
    ProductProvider productProvider, {
    required double bottomPadding,
    required double snackOffset,
  }) {
    final products = pos.visibleProducts;
    final loading = productProvider.isLoading && productProvider.products.isEmpty;

    final header = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: buildSearchBar(pos, snackOffset),
        ),
        buildCategoryChips(pos),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: buildLegend(products.length),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final scrollAll = constraints.maxHeight < 420;
        final showGrid = !loading && products.isNotEmpty;

        Widget content;
        if (loading) {
          content = const Center(child: CircularProgressIndicator());
        } else if (products.isEmpty) {
          content = buildEmpty();
        } else {
          content = buildGrid(
            products: products,
            width: constraints.maxWidth,
            pos: pos,
            productProvider: productProvider,
            bottomPadding: bottomPadding,
            snackOffset: snackOffset,
            shrink: scrollAll,
          );
        }

        if (scrollAll) {
          return ListView(
            children: [
              header,
              showGrid ? content : SizedBox(height: 240, child: content),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            header,
            Expanded(child: content),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final pos = context.watch<PosProvider>();
    final productProvider = context.watch<ProductProvider>();

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= AppConstants.wideBreakpoint;

        if (wide) {
          return Row(
            children: [
              Expanded(
                child: buildCatalog(
                  pos,
                  productProvider,
                  bottomPadding: 16,
                  snackOffset: 0,
                ),
              ),
              SizedBox(
                width: 380,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 16, 16, 16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: CartPanel(onCheckout: openCheckout),
                  ),
                ),
              ),
            ],
          );
        }

        final showBar = !pos.isCartEmpty;
        return Stack(
          children: [
            Positioned.fill(
              child: buildCatalog(
                pos,
                productProvider,
                bottomPadding: showBar ? 100 : 16,
                snackOffset: showBar ? 84 : 0,
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: IgnorePointer(
                ignoring: !showBar,
                child: AnimatedSlide(
                  offset: showBar ? Offset.zero : const Offset(0, 1.5),
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutCubic,
                  child: AnimatedOpacity(
                    opacity: showBar ? 1 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: CartSummaryBar(
                      totalItems: pos.totalItems,
                      total: pos.total,
                      onOpenCart: openCheckout,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}