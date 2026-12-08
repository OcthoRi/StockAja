import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/sku_helper.dart';
import '../../core/utils/snackbar_helper.dart';
import '../../core/utils/stock_status_helper.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/restock_provider.dart';
import '../../services/product_service.dart';
import '../../services/restock_service.dart';
import '../common/stock_status_chip.dart';

Future<void> showQuickRestockSheet(
  BuildContext context,
  int productId, {
  VoidCallback? onRequestRestock,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
      ),
      child: QuickRestockSheet(
        productId: productId,
        onRequestRestock: onRequestRestock,
      ),
    ),
  );
}

class QuickRestockSheet extends StatefulWidget {
  final int productId;
  final VoidCallback? onRequestRestock;

  const QuickRestockSheet({
    super.key,
    required this.productId,
    this.onRequestRestock,
  });

  @override
  State<QuickRestockSheet> createState() => _QuickRestockSheetState();
}

class _QuickRestockSheetState extends State<QuickRestockSheet> {
  static const int maxQty = 10000;
  static const List<int> quickAmounts = [5, 10, 50];

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController qtyController = TextEditingController();
  final TextEditingController supplierController = TextEditingController();
  String? errorMessage;

  @override
  void dispose() {
    qtyController.dispose();
    supplierController.dispose();
    super.dispose();
  }

  int get qty => int.tryParse(qtyController.text.trim()) ?? 0;

  void addQuick(int amount) {
    final next = (qty + amount).clamp(1, maxQty).toInt();
    final text = next.toString();
    setState(() {
      errorMessage = null;
      qtyController.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    });
  }

  void clearQty() {
    setState(() {
      errorMessage = null;
      qtyController.clear();
    });
  }

  Future<void> submit() async {
    FocusScope.of(context).unfocus();
    if (!formKey.currentState!.validate()) return;
    final productProvider = context.read<ProductProvider>();
    final restock = context.read<RestockProvider>();
    final auth = context.read<AuthProvider>();
    final product = productProvider.findById(widget.productId);
    if (product == null) return;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final amount = qty;
    final supplier = supplierController.text.trim();

    try {
      await restock.recordIncoming(
        productId: product.id,
        qty: amount,
        supplier: supplier.isEmpty ? 'Restock langsung gudang' : supplier,
        note: 'Restock cepat dari halaman stok',
        receivedBy: auth.user?.name ?? 'Gudang',
      );
      navigator.pop();
      showSnackOn(
        messenger,
        'Stok ${product.name} bertambah $amount unit',
        type: SnackType.success,
      );
    } on RestockException catch (error) {
      if (!mounted) return;
      setState(() => errorMessage = error.message);
    } on StockException catch (error) {
      if (!mounted) return;
      setState(() => errorMessage = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final product = context.watch<ProductProvider>().findById(widget.productId);
    final submitting = context.watch<RestockProvider>().isSubmitting;

    if (product == null) {
      return const SizedBox(
        height: 140,
        child: Center(child: Text('Produk tidak ditemukan')),
      );
    }

    final current = product.stock;
    final added = qty;
    final next = added > 0 ? current + added : current;
    final nextColor = StockStatusHelper.color(context, next);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Form(
          key: formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Restock Cepat',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: scheme.primaryContainer,
                      child: Icon(product.icon, color: scheme.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                          Text(
                            '${SkuHelper.of(product)} • ${product.category}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StockStatusChip(stock: current, showAmount: false),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: qtyController,
                enabled: !submitting,
                autofocus: true,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: Validators.quantity,
                onChanged: (_) => setState(() => errorMessage = null),
                onFieldSubmitted: (_) => submit(),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                decoration: const InputDecoration(
                  labelText: 'Jumlah barang masuk',
                  suffixText: 'unit',
                  prefixIcon: Icon(Icons.add_box_outlined),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final amount in quickAmounts) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: submitting ? null : () => addQuick(amount),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 44),
                          padding: EdgeInsets.zero,
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        child: Text('+$amount'),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  IconButton(
                    tooltip: 'Kosongkan jumlah',
                    onPressed: submitting || qtyController.text.isEmpty
                        ? null
                        : clearQty,
                    icon: const Icon(Icons.backspace_outlined),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: added > 0
                      ? nextColor.withValues(alpha: 0.08)
                      : AppColors.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: added > 0
                        ? nextColor.withValues(alpha: 0.3)
                        : AppColors.border,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Stok sekarang',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                          Text(
                            '$current unit',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: AppColors.textMuted,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            'Setelah restock',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                          Text(
                            '$next unit',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: added > 0 ? nextColor : AppColors.textDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: supplierController,
                enabled: !submitting,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Pemasok (opsional)',
                  prefixIcon: Icon(Icons.local_shipping_outlined),
                ),
              ),
              if (errorMessage != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: StockStatusHelper.emptyColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 20,
                        color: StockStatusHelper.emptyColor,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          errorMessage!,
                          style: const TextStyle(
                            color: StockStatusHelper.emptyColor,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: submitting ? null : submit,
                icon: submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.add_circle_outline),
                label: const Text('Tambah Stok'),
              ),
              if (widget.onRequestRestock != null)
                TextButton.icon(
                  onPressed: submitting
                      ? null
                      : () {
                          Navigator.of(context).pop();
                          widget.onRequestRestock!();
                        },
                  icon: const Icon(Icons.assignment_outlined, size: 18),
                  label: const Text('Ajukan restock ke Manager'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}