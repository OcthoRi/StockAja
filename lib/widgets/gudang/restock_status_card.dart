import 'package:flutter/material.dart';

import '../../core/utils/date_formatter.dart';
import '../../models/restock_request_model.dart';

class RestockStatusCard extends StatelessWidget {
  final RestockRequestModel request;
  final VoidCallback? onReceive;
  final Widget? footer;

  const RestockStatusCard({
    super.key,
    required this.request,
    this.onReceive,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final status = request.status;
    final approved = status == RestockStatus.approved;

    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.productName,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(request.id, style: textTheme.bodySmall),
                    ],
                  ),
                ),
                _StatusBadge(status: status),
              ],
            ),
            const SizedBox(height: 12),
            _DetailLine(
              icon: Icons.inventory_2_outlined,
              text: 'Jumlah diminta: ${request.qty} unit',
            ),
            _DetailLine(
              icon: Icons.person_outline,
              text:
                  'Diajukan ${request.requestedBy} • ${DateFormatter.dateTime(request.requestedAt)}',
            ),
            if (request.note.isNotEmpty)
              _DetailLine(icon: Icons.notes, text: request.note),
            if (request.reviewedBy != null && request.reviewedAt != null)
              _DetailLine(
                icon: approved ? Icons.verified_outlined : Icons.block,
                text:
                    '${approved ? 'Disetujui' : 'Ditolak'} oleh ${request.reviewedBy} • ${DateFormatter.dateTime(request.reviewedAt!)}',
              ),
            if (status == RestockStatus.rejected &&
                request.reviewNote != null &&
                request.reviewNote!.isNotEmpty)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Alasan: ${request.reviewNote}',
                  style: textTheme.bodySmall?.copyWith(color: Colors.red.shade900),
                ),
              ),
            if (approved)
              _DetailLine(
                icon: request.isReceived
                    ? Icons.check_circle_outline
                    : Icons.local_shipping_outlined,
                text: request.isReceived
                    ? 'Barang sudah diterima'
                    : 'Menunggu penerimaan barang',
                color: request.isReceived
                    ? Colors.green.shade700
                    : Colors.orange.shade800,
              ),
            if (onReceive != null && request.awaitingReceipt) ...[
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: onReceive,
                icon: const Icon(Icons.move_to_inbox),
                label: const Text('Catat Penerimaan'),
              ),
            ],
            if (footer != null) ...[
              const SizedBox(height: 12),
              footer!,
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final RestockStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = status.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? color;

  const _DetailLine({required this.icon, required this.text, this.color});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tone = color ?? Theme.of(context).colorScheme.outline;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: tone),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: textTheme.bodyMedium?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}