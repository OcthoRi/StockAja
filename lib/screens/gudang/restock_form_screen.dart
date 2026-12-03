import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/utils/snackbar_helper.dart';
import '../../core/utils/validators.dart';
import '../../models/product_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/restock_provider.dart';
import '../../services/restock_service.dart';
import '../../widgets/common/stock_status_chip.dart';

class RestockFormScreen extends StatefulWidget {
  final int? initialProductId;

  const RestockFormScreen({super.key, this.initialProductId});

  @override
  State<RestockFormScreen> createState() => _RestockFormScreenState();
}

class _RestockFormScreenState extends State<RestockFormScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController qtyController = TextEditingController();
  final TextEditingController noteController = TextEditingController();
  int? selectedProductId;

  @override
  void initState() {
    super.initState();
    selectedProductId = widget.initialProductId;
  }

  @override
  void dispose() {
    qtyController.dispose();
    noteController.dispose();
    super.dispose();
  }

  void addQuantity(int amount) {
    final current = int.tryParse(qtyController.text) ?? 0;
    setState(() => qtyController.text = (current + amount).toString());
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;
    final restock = context.read<RestockProvider>();
    final auth = context.read<AuthProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await restock.submitRequest(
        productId: selectedProductId!,
        qty: int.parse(qtyController.text.trim()),
        note: noteController.text.trim(),
        requestedBy: auth.user?.name ?? 'Gudang',
      );
      navigator.pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Pengajuan restock dikirim dengan status Pending'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    } on RestockException catch (error) {
      if (!mounted) return;
      showSnack(context, error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final products = context.watch<ProductProvider>().products;
    final restock = context.watch<RestockProvider>();
    ProductModel? selected;
    for (final product in products) {
      if (product.id == selectedProductId) selected = product;
    }
    final hasPending = selected != null && restock.hasPendingFor(selected.id);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Text('Ajukan Restock'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Form(
            key: formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                DropdownButtonFormField<int>(
                  initialValue: selectedProductId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Pilih barang',
                    prefixIcon: Icon(Icons.inventory_2_outlined),
                  ),
                  items: [
                    for (final product in products)
                      DropdownMenuItem<int>(
                        value: product.id,
                        child: Text(
                          '${product.name} • stok ${product.stock}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (value) => setState(() => selectedProductId = value),
                  validator: (value) =>
                      value == null ? 'Pilih barang terlebih dahulu' : null,
                ),
                if (selected != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: scheme.primaryContainer,
                          child: Icon(selected.icon, color: scheme.primary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                selected.name,
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                'Stok saat ini: ${selected.stock} unit',
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        StockStatusChip(stock: selected.stock, showAmount: false),
                      ],
                    ),
                  ),
                ],
                if (hasPending) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.orange.shade800),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Barang ini masih memiliki pengajuan Pending. Pastikan tidak terjadi pengajuan ganda.',
                            style: textTheme.bodySmall?.copyWith(
                              color: Colors.orange.shade900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                TextFormField(
                  controller: qtyController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: Validators.quantity,
                  decoration: const InputDecoration(
                    labelText: 'Jumlah restock',
                    suffixText: 'unit',
                    prefixIcon: Icon(Icons.numbers),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final amount in const [10, 25, 50, 100])
                      ActionChip(
                        label: Text('+$amount'),
                        onPressed: () => addQuantity(amount),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: noteController,
                  maxLines: 3,
                  maxLength: 200,
                  decoration: const InputDecoration(
                    labelText: 'Catatan (opsional)',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, size: 18, color: scheme.outline),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Pengajuan berstatus Pending sampai ditinjau oleh Manager.',
                        style: textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            onPressed: restock.isSubmitting ? null : submit,
            icon: restock.isSubmitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : const Icon(Icons.send),
            label: const Text('Kirim Pengajuan'),
          ),
        ),
      ),
    );
  }
}