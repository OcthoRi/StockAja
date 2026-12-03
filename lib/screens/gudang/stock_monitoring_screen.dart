import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/stock_status_helper.dart';
import '../../models/product_model.dart';
import '../../providers/product_provider.dart';
import '../../providers/restock_provider.dart';
import '../../widgets/common/empty_state_view.dart';
import '../../widgets/gudang/stock_list_tile.dart';
import 'restock_form_screen.dart';

class StockMonitoringScreen extends StatefulWidget {
  const StockMonitoringScreen({super.key});

  @override
  State<StockMonitoringScreen> createState() => _StockMonitoringScreenState();
}

class _StockMonitoringScreenState extends State<StockMonitoringScreen> {
  String query = '';
  StockStatus? filter;

  void openRestockForm(int productId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RestockFormScreen(initialProductId: productId),
      ),
    );
  }

  int countOf(List<ProductModel> products, StockStatus status) => products
      .where((product) => StockStatusHelper.of(product.stock) == status)
      .length;

  Widget buildFilterChip(String label, StockStatus? value, int count) {
    return ChoiceChip(
      label: Text('$label ($count)'),
      selected: filter == value,
      onSelected: (_) => setState(() => filter = value),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final productProvider = context.watch<ProductProvider>();
    final restock = context.watch<RestockProvider>();
    final all = productProvider.products;
    final keyword = query.trim().toLowerCase();

    final filtered = all.where((product) {
      final matchStatus =
          filter == null || StockStatusHelper.of(product.stock) == filter;
      return matchStatus && product.name.toLowerCase().contains(keyword);
    }).toList()
      ..sort((a, b) => a.stock.compareTo(b.stock));

    final lowCount = countOf(all, StockStatus.low);
    final emptyCount = countOf(all, StockStatus.empty);
    final urgent = lowCount + emptyCount;

    Widget body;
    if (productProvider.isLoading && all.isEmpty) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      body = RefreshIndicator(
        onRefresh: productProvider.loadProducts,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            if (urgent > 0)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: Colors.orange.shade800),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '$urgent produk menipis atau habis. Segera ajukan restock.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: Colors.orange.shade900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            TextField(
              onChanged: (value) => setState(() => query = value),
              decoration: const InputDecoration(
                hintText: 'Cari nama barang',
                prefixIcon: Icon(Icons.search),
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                buildFilterChip('Semua', null, all.length),
                buildFilterChip(
                  'Aman',
                  StockStatus.available,
                  countOf(all, StockStatus.available),
                ),
                buildFilterChip('Menipis', StockStatus.low, lowCount),
                buildFilterChip('Habis', StockStatus.empty, emptyCount),
              ],
            ),
            const SizedBox(height: 16),
            if (filtered.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 32),
                child: EmptyStateView(
                  icon: Icons.search_off,
                  message: 'Barang tidak ditemukan',
                ),
              )
            else
              for (final product in filtered)
                StockListTile(
                  product: product,
                  hasPendingRestock: restock.hasPendingFor(product.id),
                  onRestock: () => openRestockForm(product.id),
                ),
          ],
        ),
      );
    }

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: body,
      ),
    );
  }
}