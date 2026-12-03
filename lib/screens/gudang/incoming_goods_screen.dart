import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/utils/date_formatter.dart';
import '../../core/utils/snackbar_helper.dart';
import '../../core/utils/validators.dart';
import '../../models/incoming_goods_model.dart';
import '../../models/restock_request_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/restock_provider.dart';
import '../../services/restock_service.dart';
import '../../widgets/common/empty_state_view.dart';
import '../../widgets/gudang/restock_status_card.dart';

class IncomingGoodsScreen extends StatelessWidget {
  const IncomingGoodsScreen({super.key});

  void _openForm(BuildContext context, {RestockRequestModel? request}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
        ),
        child: _IncomingFormSheet(request: request),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final restock = context.watch<RestockProvider>();
    final waiting = restock.awaitingReceipt;
    final history = restock.incomingGoods;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Catat Barang Masuk'),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: RefreshIndicator(
            onRefresh: restock.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                Text(
                  'Menunggu penerimaan (${waiting.length})',
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                if (waiting.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: EmptyStateView(
                      icon: Icons.local_shipping_outlined,
                      message: 'Tidak ada barang yang menunggu diterima',
                    ),
                  )
                else
                  for (final request in waiting)
                    RestockStatusCard(
                      request: request,
                      onReceive: () => _openForm(context, request: request),
                    ),
                const SizedBox(height: 16),
                Text(
                  'Riwayat penerimaan',
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                if (history.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: EmptyStateView(
                      icon: Icons.move_to_inbox_outlined,
                      message: 'Belum ada penerimaan barang',
                    ),
                  )
                else
                  for (final record in history) _IncomingTile(record: record),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IncomingTile extends StatelessWidget {
  final IncomingGoodsModel record;

  const _IncomingTile({required this.record});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final badgeColor =
        record.addedStock ? Colors.green.shade700 : scheme.outline;
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ListTile(
        isThreeLine: true,
        leading: CircleAvatar(
          backgroundColor: scheme.primaryContainer,
          child: Icon(Icons.move_to_inbox, color: scheme.primary),
        ),
        title: Text(
          record.productName,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          '${record.qty} unit • ${record.supplier}\n${DateFormatter.dateTime(record.receivedAt)} • ${record.receivedBy}',
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: badgeColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            record.addedStock ? 'Stok +${record.qty}' : 'Dari restock',
            style: TextStyle(
              color: badgeColor,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _IncomingFormSheet extends StatefulWidget {
  final RestockRequestModel? request;

  const _IncomingFormSheet({this.request});

  @override
  State<_IncomingFormSheet> createState() => _IncomingFormSheetState();
}

class _IncomingFormSheetState extends State<_IncomingFormSheet> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController supplierController = TextEditingController();
  final TextEditingController noteController = TextEditingController();
  late final TextEditingController qtyController =
      TextEditingController(text: widget.request?.qty.toString() ?? '');
  late int? selectedProductId = widget.request?.productId;

  bool get linked => widget.request != null;

  @override
  void dispose() {
    supplierController.dispose();
    noteController.dispose();
    qtyController.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;
    final restock = context.read<RestockProvider>();
    final auth = context.read<AuthProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final qty = int.parse(qtyController.text.trim());
    try {
      await restock.recordIncoming(
        productId: selectedProductId!,
        qty: qty,
        supplier: supplierController.text.trim(),
        note: noteController.text.trim(),
        receivedBy: auth.user?.name ?? 'Gudang',
        restockId: widget.request?.id,
      );
      navigator.pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              linked
                  ? 'Penerimaan dicatat dan pengajuan ditandai diterima'
                  : 'Barang masuk dicatat, stok bertambah $qty unit',
            ),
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
    final textTheme = Theme.of(context).textTheme;
    final products = context.watch<ProductProvider>().products;
    final restock = context.watch<RestockProvider>();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                linked ? 'Catat Penerimaan Restock' : 'Catat Barang Masuk',
                style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: selectedProductId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Barang',
                  prefixIcon: Icon(Icons.inventory_2_outlined),
                ),
                items: [
                  for (final product in products)
                    DropdownMenuItem<int>(
                      value: product.id,
                      child: Text(product.name, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: linked
                    ? null
                    : (value) => setState(() => selectedProductId = value),
                validator: (value) =>
                    value == null ? 'Pilih barang terlebih dahulu' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: qtyController,
                readOnly: linked,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: Validators.quantity,
                decoration: const InputDecoration(
                  labelText: 'Jumlah diterima',
                  suffixText: 'unit',
                  prefixIcon: Icon(Icons.numbers),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: supplierController,
                textCapitalization: TextCapitalization.words,
                validator: (value) => Validators.requiredText(value, 'Pemasok'),
                decoration: const InputDecoration(
                  labelText: 'Pemasok / pengirim',
                  prefixIcon: Icon(Icons.local_shipping_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: noteController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Catatan kondisi barang (opsional)',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 18,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      linked
                          ? 'Stok sudah ditambahkan saat pengajuan disetujui. Penerimaan ini dicatat sebagai bukti dan menandai pengajuan sebagai diterima.'
                          : 'Stok produk akan langsung bertambah sesuai jumlah yang diterima.',
                      style: textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: restock.isSubmitting ? null : submit,
                child: restock.isSubmitting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : const Text('Simpan Penerimaan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}