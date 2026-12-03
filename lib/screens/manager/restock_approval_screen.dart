import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/snackbar_helper.dart';
import '../../core/utils/validators.dart';
import '../../models/product_model.dart';
import '../../models/restock_request_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/restock_provider.dart';
import '../../services/restock_service.dart';
import '../../widgets/common/empty_state_view.dart';
import '../../widgets/gudang/restock_status_card.dart';

class RestockApprovalScreen extends StatefulWidget {
  const RestockApprovalScreen({super.key});

  @override
  State<RestockApprovalScreen> createState() => _RestockApprovalScreenState();
}

class _RestockApprovalScreenState extends State<RestockApprovalScreen> {
  RestockStatus? filter = RestockStatus.pending;

  Future<void> approve(RestockRequestModel request) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.check_circle_outline, size: 40),
        title: const Text('Setujui restock?'),
        content: Text(
          'Stok ${request.productName} akan bertambah ${request.qty} unit.',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Setujui'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final restock = context.read<RestockProvider>();
    final reviewer = context.read<AuthProvider>().user?.name ?? 'Manager';
    try {
      await restock.approve(request.id, reviewer);
      if (!mounted) return;
      showSnack(
        context,
        'Disetujui. Stok ${request.productName} bertambah ${request.qty} unit',
      );
    } on RestockException catch (error) {
      if (!mounted) return;
      showSnack(context, error.message);
    }
  }

  Future<void> reject(RestockRequestModel request) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => _RejectDialog(productName: request.productName),
    );
    if (reason == null || !mounted) return;
    final restock = context.read<RestockProvider>();
    final reviewer = context.read<AuthProvider>().user?.name ?? 'Manager';
    try {
      await restock.reject(request.id, reviewer, reason);
      if (!mounted) return;
      showSnack(context, 'Pengajuan ${request.productName} ditolak');
    } on RestockException catch (error) {
      if (!mounted) return;
      showSnack(context, error.message);
    }
  }

  Widget? buildFooter(
    RestockRequestModel request,
    ProductModel? product,
    bool busy,
  ) {
    if (request.status != RestockStatus.pending) return null;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (product != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.inventory_2_outlined, size: 18, color: scheme.outline),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Stok saat ini ${product.stock} unit, menjadi ${product.stock + request.qty} unit setelah disetujui',
                      style: textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: scheme.error,
                  minimumSize: const Size(0, 48),
                ),
                onPressed: busy ? null : () => reject(request),
                icon: const Icon(Icons.close),
                label: const Text('Tolak'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: busy ? null : () => approve(request),
                icon: const Icon(Icons.check),
                label: const Text('Setujui'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget buildFilterChip(String label, RestockStatus? value, int count) {
    return ChoiceChip(
      label: Text('$label ($count)'),
      selected: filter == value,
      onSelected: (_) => setState(() => filter = value),
    );
  }

  @override
  Widget build(BuildContext context) {
    final restock = context.watch<RestockProvider>();
    final productProvider = context.watch<ProductProvider>();
    final list = restock.byStatus(filter);

    Widget content;
    if (restock.isLoading && restock.requests.isEmpty) {
      content = const Padding(
        padding: EdgeInsets.only(top: 48),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (list.isEmpty) {
      content = const Padding(
        padding: EdgeInsets.only(top: 48),
        child: EmptyStateView(
          icon: Icons.assignment_turned_in_outlined,
          message: 'Tidak ada pengajuan pada kategori ini',
        ),
      );
    } else {
      content = Column(
        children: [
          for (final request in list)
            RestockStatusCard(
              request: request,
              footer: buildFooter(
                request,
                productProvider.findById(request.productId),
                restock.isSubmitting,
              ),
            ),
        ],
      );
    }

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: RefreshIndicator(
          onRefresh: restock.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  buildFilterChip(
                    'Pending',
                    RestockStatus.pending,
                    restock.countByStatus(RestockStatus.pending),
                  ),
                  buildFilterChip(
                    'Approved',
                    RestockStatus.approved,
                    restock.countByStatus(RestockStatus.approved),
                  ),
                  buildFilterChip(
                    'Rejected',
                    RestockStatus.rejected,
                    restock.countByStatus(RestockStatus.rejected),
                  ),
                  buildFilterChip('Semua', null, restock.requests.length),
                ],
              ),
              const SizedBox(height: 16),
              content,
            ],
          ),
        ),
      ),
    );
  }
}

class _RejectDialog extends StatefulWidget {
  final String productName;

  const _RejectDialog({required this.productName});

  @override
  State<_RejectDialog> createState() => _RejectDialogState();
}

class _RejectDialogState extends State<_RejectDialog> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: const Text('Tolak pengajuan?'),
      content: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Berikan alasan penolakan untuk ${widget.productName}.'),
            const SizedBox(height: 12),
            TextFormField(
              controller: controller,
              maxLines: 3,
              maxLength: 150,
              validator: (value) => Validators.requiredText(value, 'Alasan'),
              decoration: const InputDecoration(
                labelText: 'Alasan penolakan',
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 44),
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
          ),
          onPressed: () {
            if (formKey.currentState!.validate()) {
              Navigator.of(context).pop(controller.text.trim());
            }
          },
          child: const Text('Tolak'),
        ),
      ],
    );
  }
}