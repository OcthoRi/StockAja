import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/currency_formatter.dart';
import '../../core/utils/rupiah_input_formatter.dart';
import '../../core/utils/snackbar_helper.dart';
import '../../models/transaction_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/pos_provider.dart';
import '../../services/product_service.dart';
import '../../services/transaction_service.dart';
import '../../widgets/common/empty_state_view.dart';
import '../../widgets/kasir/cart_item_tile.dart';
import '../../widgets/kasir/payment_method_selector.dart';
import '../../widgets/kasir/price_summary.dart';
import '../../widgets/kasir/receipt_view.dart';

class CartCheckoutScreen extends StatefulWidget {
  const CartCheckoutScreen({super.key});

  @override
  State<CartCheckoutScreen> createState() => _CartCheckoutScreenState();
}

class _CartCheckoutScreenState extends State<CartCheckoutScreen> {
  static const Color _green = Color(0xFF059669);
  static const Color _red = Color(0xFFDC2626);
  static const Color _grey = Color(0xFF64748B);

  PaymentMethod method = PaymentMethod.cash;
  final TextEditingController cashController = TextEditingController();

  @override
  void dispose() {
    cashController.dispose();
    super.dispose();
  }

  int get cashAmount => int.tryParse(cashController.text.replaceAll('.', '')) ?? 0;

  void setCash(int value) {
    setState(() => cashController.text = thousands(value));
  }

  List<int> suggestedCash(int total) {
    final options = <int>{};
    for (final step in const [10000, 50000, 100000]) {
      options.add(((total + step - 1) ~/ step) * step);
    }
    return options.where((value) => value > total).toList()..sort();
  }

  Future<bool> confirmPayment({required int total, required int paid}) async {
    final scheme = Theme.of(context).colorScheme;
    final isCash = method == PaymentMethod.cash;
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(Icons.fact_check_outlined, size: 40, color: scheme.primary),
        title: const Text('Konfirmasi pembayaran'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ConfirmRow(label: 'Metode', value: method.label),
            _ConfirmRow(label: 'Total belanja', value: rupiah(total), bold: true),
            if (isCash) ...[
              _ConfirmRow(label: 'Uang diterima', value: rupiah(paid)),
              _ConfirmRow(label: 'Kembalian', value: rupiah(paid - total)),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Bayar'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> showStockError(String message) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.inventory_2_outlined, size: 40, color: _red),
        title: const Text('Stok tidak mencukupi'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              'Kurangi jumlah atau hapus item tersebut dari keranjang, lalu coba lagi.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Periksa Keranjang'),
          ),
        ],
      ),
    );
  }

  Future<void> pay() async {
    final pos = context.read<PosProvider>();
    final auth = context.read<AuthProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final paid = method == PaymentMethod.cash ? cashAmount : pos.total;

    final confirmed = await confirmPayment(total: pos.total, paid: paid);
    if (!confirmed || !mounted) return;

    try {
      final transaction = await pos.checkout(
        method: method,
        amountPaid: paid,
        cashierName: auth.user?.name ?? 'Kasir',
      );
      if (!mounted) return;
      await showReceiptSheet(context, transaction);
      if (!mounted) return;
      navigator.pop();
      showSnackOn(
        messenger,
        'Transaksi ${transaction.id} berhasil disimpan',
        type: SnackType.success,
      );
    } on StockException catch (error) {
      if (!mounted) return;
      await showStockError(error.message);
    } on CheckoutException catch (error) {
      if (!mounted) return;
      showSnack(context, error.message, type: SnackType.error);
    }
  }

  Widget buildChangeCard(int total, int paid) {
    final empty = paid == 0;
    final enough = paid >= total;
    final Color color = empty ? _grey : (enough ? _green : _red);
    final IconData icon = empty
        ? Icons.payments_outlined
        : (enough ? Icons.check_circle : Icons.error_outline);
    final label = (!empty && !enough) ? 'Uang kurang' : 'Kembalian';
    final value = empty ? 'Rp 0' : rupiah((paid - total).abs());

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final pos = context.watch<PosProvider>();
    final items = pos.cartItems;
    final total = pos.total;
    final isCash = method == PaymentMethod.cash;
    final paid = isCash ? cashAmount : total;
    final enough = paid >= total;
    final canPay = items.isNotEmpty && enough && !pos.isProcessing;
    final suggestions = suggestedCash(total);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Text('Keranjang & Pembayaran'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _SectionCard(
                title: 'Item belanja (${pos.totalItems})',
                trailing: TextButton(
                  onPressed: items.isEmpty ? null : pos.clearCart,
                  child: const Text('Kosongkan'),
                ),
                child: items.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: EmptyStateView(
                          icon: Icons.shopping_cart_outlined,
                          message: 'Keranjang kosong',
                        ),
                      )
                    : Column(
                        children: [
                          for (var i = 0; i < items.length; i++) ...[
                            if (i > 0) const Divider(height: 1),
                            CartItemTile(
                              item: items[i],
                              onChangeQty: (delta) {
                                final message = pos.changeQuantity(
                                  items[i].product.id,
                                  delta,
                                );
                                if (message != null) {
                                  showSnack(
                                    context,
                                    message,
                                    type: SnackType.warning,
                                  );
                                }
                              },
                              onRemove: () => pos.removeItem(items[i].product.id),
                            ),
                          ],
                        ],
                      ),
              ),
              const SizedBox(height: 12),
              _SectionCard(
                title: 'Ringkasan',
                child: PriceSummary(
                  subtotal: pos.subtotal,
                  tax: pos.tax,
                  total: total,
                ),
              ),
              const SizedBox(height: 12),
              _SectionCard(
                title: 'Metode pembayaran',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PaymentMethodSelector(
                      value: method,
                      onChanged: (value) => setState(() => method = value),
                    ),
                    const SizedBox(height: 16),
                    if (isCash) ...[
                      TextField(
                        controller: cashController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [RupiahInputFormatter()],
                        onChanged: (_) => setState(() {}),
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Uang diterima',
                          prefixText: 'Rp ',
                          suffixIcon: cashController.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Hapus',
                                  onPressed: () =>
                                      setState(() => cashController.clear()),
                                  icon: const Icon(Icons.close),
                                ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ActionChip(
                            avatar: const Icon(Icons.check_circle_outline, size: 18),
                            label: const Text('Uang pas'),
                            onPressed: items.isEmpty ? null : () => setCash(total),
                          ),
                          for (final amount in suggestions.take(3))
                            ActionChip(
                              label: Text(rupiah(amount)),
                              onPressed: items.isEmpty ? null : () => setCash(amount),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      buildChangeCard(total, paid),
                    ] else
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              method.icon,
                              size: 20,
                              color: scheme.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                method == PaymentMethod.qris
                                    ? 'Tunjukkan kode QRIS kepada pelanggan, lalu tekan Bayar setelah pembayaran diterima (simulasi).'
                                    : 'Gesek atau tap kartu debit pada mesin EDC, lalu tekan Bayar setelah transaksi disetujui (simulasi).',
                                style: textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: FilledButton.icon(
                  onPressed: canPay ? pay : null,
                  icon: pos.isProcessing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check_circle_outline),
                  label: Text('Bayar ${rupiah(total)}'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ConfirmRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const _ConfirmRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
      fontSize: bold ? 16 : 14,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(width: 16),
          Flexible(
            child: Text(value, textAlign: TextAlign.end, style: style),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? trailing;

  const _SectionCard({required this.title, required this.child, this.trailing});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}