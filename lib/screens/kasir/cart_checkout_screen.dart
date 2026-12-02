import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/snackbar_helper.dart';
import '../../models/transaction_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/pos_provider.dart';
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
  PaymentMethod method = PaymentMethod.cash;
  final TextEditingController cashController = TextEditingController();

  @override
  void dispose() {
    cashController.dispose();
    super.dispose();
  }

  int get cashAmount => int.tryParse(cashController.text) ?? 0;

  void setCash(int value) {
    setState(() => cashController.text = value.toString());
  }

  Future<void> pay() async {
    final pos = context.read<PosProvider>();
    final auth = context.read<AuthProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final transaction = await pos.checkout(
        method: method,
        amountPaid: method == PaymentMethod.cash ? cashAmount : pos.total,
        cashierName: auth.user?.name ?? 'Kasir',
      );
      if (!mounted) return;
      await showReceiptSheet(context, transaction);
      if (!mounted) return;
      navigator.pop();
    } on CheckoutException catch (error) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(error.message),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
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
                title: 'Item belanja',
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
                          for (final item in items)
                            CartItemTile(
                              item: item,
                              onChangeQty: (delta) {
                                final message =
                                    pos.changeQuantity(item.product.id, delta);
                                if (message != null) showSnack(context, message);
                              },
                              onRemove: () => pos.removeItem(item.product.id),
                            ),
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
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Uang diterima',
                          prefixText: 'Rp ',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ActionChip(
                            label: const Text('Uang pas'),
                            onPressed: () => setCash(total),
                          ),
                          for (final amount in const [50000, 100000, 200000])
                            ActionChip(
                              label: Text(rupiah(amount)),
                              onPressed: () => setCash(amount),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            enough ? 'Kembalian' : 'Kurang',
                            style: textTheme.titleSmall,
                          ),
                          Text(
                            rupiah((paid - total).abs()),
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: enough ? scheme.primary : scheme.error,
                            ),
                          ),
                        ],
                      ),
                    ] else
                      Text(
                        method == PaymentMethod.qris
                            ? 'Tunjukkan kode QRIS kepada pelanggan, lalu tekan Bayar setelah pembayaran diterima (simulasi).'
                            : 'Gesek atau tap kartu debit pada mesin EDC, lalu tekan Bayar setelah transaksi disetujui (simulasi).',
                        style: textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            onPressed: canPay ? pay : null,
            icon: pos.isProcessing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : const Icon(Icons.check_circle_outline),
            label: Text('Bayar ${rupiah(total)}'),
          ),
        ),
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
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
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
                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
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