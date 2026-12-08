import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/sku_helper.dart';
import '../../core/utils/stock_status_helper.dart';
import '../../models/product_model.dart';
import '../../providers/product_provider.dart';
import '../../providers/restock_provider.dart';
import '../../widgets/common/empty_state_view.dart';
import '../../widgets/gudang/stock_list_tile.dart';
import '../../widgets/gudang/stock_summary_card.dart';

class StockMonitoringScreen extends StatefulWidget {
  const StockMonitoringScreen({super.key});

  @override
  State<StockMonitoringScreen> createState() => _StockMonitoringScreenState();
}

class _StockMonitoringScreenState extends State<StockMonitoringScreen> {
  final TextEditingController searchController = TextEditingController();
  String query = '';
  StockStatus? filter;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  int countOf(List<ProductModel> products, StockStatus status) => products
      .where((product) => StockStatusHelper.of(product.stock) == status)
      .length;

  void resetFilters() {
    searchController.clear();
    setState(() {
      query = '';
      filter = null;
    });
  }

  void toggleFilter(StockStatus status) {
    setState(() => filter = filter == status ? null : status);
  }

  OutlineInputBorder searchBorder(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  Widget buildSearchField() {
    final scheme = Theme.of(context).colorScheme;
    return TextField(
      controller: searchController,
      onChanged: (value) => setState(() => query = value),
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Cari nama, kategori, atau SKU',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: query.isEmpty
            ? null
            : IconButton(
                tooltip: 'Hapus pencarian',
                onPressed: () {
                  searchController.clear();
                  setState(() => query = '');
                },
                icon: const Icon(Icons.close),
              ),
        filled: true,
        fillColor: Colors.white,
        border: searchBorder(AppColors.border),
        enabledBorder: searchBorder(AppColors.border),
        focusedBorder: searchBorder(scheme.primary, 1.8),
      ),
    );
  }

  Widget buildFilterChip({
    required String label,
    required StockStatus? value,
    required int count,
    required Color color,
  }) {
    final selected = filter == value;
    return ChoiceChip(
      label: Text('$label ($count)'),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => setState(() => filter = value),
      selectedColor: color,
      backgroundColor: Colors.white,
      side: BorderSide(color: selected ? color : AppColors.border),
      shape: const StadiumBorder(),
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppColors.textDark,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final productProvider = context.watch<ProductProvider>();
    final restock = context.watch<RestockProvider>();
    final all = productProvider.products;
    final keyword = query.trim().toLowerCase();

    final availableCount = countOf(all, StockStatus.available);
    final lowCount = countOf(all, StockStatus.low);
    final emptyCount = countOf(all, StockStatus.empty);

    final filtered = all.where((product) {
      final matchStatus =
          filter == null || StockStatusHelper.of(product.stock) == filter;
      final matchQuery = keyword.isEmpty ||
          product.name.toLowerCase().contains(keyword) ||
          product.category.toLowerCase().contains(keyword) ||
          SkuHelper.of(product).toLowerCase().contains(keyword);
      return matchStatus && matchQuery;
    }).toList()
      ..sort((a, b) => a.stock.compareTo(b.stock));

    Widget content;
    if (productProvider.isLoading && all.isEmpty) {
      content = const Center(child: CircularProgressIndicator());
    } else {
      content = RefreshIndicator(
        onRefresh: productProvider.loadProducts,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Row(
              children: [
                Expanded(
                  child: StockSummaryCard(
                    icon: Icons.inventory_2_outlined,
                    label: 'Total Produk',
                    value: all.length,
                    color: scheme.primary,
                    selected: filter == null,
                    onTap: () => setState(() => filter = null),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StockSummaryCard(
                    icon: Icons.warning_amber_rounded,
                    label: 'Stok Menipis',
                    value: lowCount,
                    color: StockStatusHelper.lowColor,
                    selected: filter == StockStatus.low,
                    onTap: () => toggleFilter(StockStatus.low),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StockSummaryCard(
                    icon: Icons.remove_shopping_cart_outlined,
                    label: 'Stok Habis',
                    value: emptyCount,
                    color: StockStatusHelper.emptyColor,
                    selected: filter == StockStatus.empty,
                    onTap: () => toggleFilter(StockStatus.empty),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            buildSearchField(),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  buildFilterChip(
                    label: 'Semua',
                    value: null,
                    count: all.length,
                    color: scheme.primary,
                  ),
                  const SizedBox(width: 8),
                  buildFilterChip(
                    label: 'Stok Aman',
                    value: StockStatus.available,
                    count: availableCount,
                    color: StockStatusHelper.availableColor,
                  ),
                  const SizedBox(width: 8),
                  buildFilterChip(
                    label: 'Menipis',
                    value: StockStatus.low,
                    count: lowCount,
                    color: StockStatusHelper.lowColor,
                  ),
                  const SizedBox(width: 8),
                  buildFilterChip(
                    label: 'Habis',
                    value: StockStatus.empty,
                    count: emptyCount,
                    color: StockStatusHelper.emptyColor,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Text(
                  '${filtered.length} produk',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Diurutkan dari stok terendah',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (filtered.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Column(
                  children: [
                    const EmptyStateView(
                      icon: Icons.search_off,
                      message: 'Produk tidak ditemukan',
                    ),
                    TextButton(
                      onPressed: resetFilters,
                      child: const Text('Reset filter'),
                    ),
                  ],
                ),
              )
            else
              for (final product in filtered)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: StockListTile(
                    product: product,
                    hasPendingRestock: restock.hasPendingFor(product.id),
                  ),
                ),
          ],
        ),
      );
    }

    return ColoredBox(
      color: AppColors.background,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: content,
        ),
      ),
    );
  }
}