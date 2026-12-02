import 'package:flutter/material.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/snackbar_helper.dart';
import '../../models/transaction_model.dart';
import 'price_summary.dart';

Future<void> showReceiptSheet(BuildContext context, TransactionModel transaction) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => SizedBox(
      height: MediaQuery.of(sheetContext).size.height * 0.88,
      child: ReceiptView(transaction: transaction),
    ),
  );
}

class ReceiptView extends StatelessWidget {
  final TransactionModel transaction;

  const ReceiptView({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isCash = transaction.paymentMethod == PaymentMethod.cash;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.receipt_long, size: 32, color: scheme.primary),
                  const SizedBox(height: 8),
                  Text(
                    'StockAja',
                    textAlign: TextAlign.center,
                    style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'Struk Pembelian',
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall,
                  ),
                  const Divider(height: 28),
                  _InfoRow(label: 'No. Transaksi', value: transaction.id),
                  _InfoRow(
                    label: 'Waktu',
                    value: DateFormatter.dateTime(transaction.createdAt),
                  ),
                  _InfoRow(label: 'Kasir', value: transaction.cashierName),
                  const Divider(height: 28),
                  for (final item in transaction.items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${item.qty} x ${rupiah(item.price)}',
                                style: textTheme.bodySmall,
                              ),
                              Text(rupiah(item.subtotal), style: textTheme.bodyMedium),
                            ],
                          ),
                        ],
                      ),
                    ),
                  const Divider(height: 24),
                  PriceSummary(
                    subtotal: transaction.subtotal,
                    tax: transaction.tax,
                    total: transaction.total,
                  ),
                  const Divider(height: 28),
                  _InfoRow(
                    label: 'Pembayaran',
                    value: transaction.paymentMethod.label,
                  ),
                  _InfoRow(label: 'Dibayar', value: rupiah(transaction.amountPaid)),
                  if (isCash)
                    _InfoRow(label: 'Kembalian', value: rupiah(transaction.change)),
                  const SizedBox(height: 20),
                  Text(
                    'Terima kasih telah berbelanja',
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 52)),
                    onPressed: () =>
                        showSnack(context, 'Struk dikirim ke printer (simulasi)'),
                    icon: const Icon(Icons.print_outlined),
                    label: const Text('Cetak'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Selesai'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: textTheme.bodySmall),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}