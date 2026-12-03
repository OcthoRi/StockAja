import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/snackbar_helper.dart';
import '../../models/daily_report_model.dart';
import '../../models/transaction_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/report_provider.dart';
import '../../services/report_service.dart';
import '../../widgets/common/empty_state_view.dart';

class DailyReportScreen extends StatelessWidget {
  const DailyReportScreen({super.key});

  Future<void> _validate(BuildContext context, DailyReportModel report) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.fact_check_outlined, size: 40),
        title: const Text('Validasi laporan?'),
        content: Text(
          'Laporan ${DateFormatter.date(report.date)} dengan pendapatan ${rupiah(report.revenue)} akan ditandai sebagai valid.',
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
            child: const Text('Validasi'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final provider = context.read<ReportProvider>();
    final validator = context.read<AuthProvider>().user?.name ?? 'Manager';
    try {
      await provider.validate(report.key, validator);
      if (!context.mounted) return;
      showSnack(context, 'Laporan ${DateFormatter.date(report.date)} divalidasi');
    } on ReportException catch (error) {
      if (!context.mounted) return;
      showSnack(context, error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final provider = context.watch<ReportProvider>();
    final reports = provider.reports;
    final pending = provider.pendingValidationCount;

    if (provider.isLoading && reports.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: RefreshIndicator(
          onRefresh: provider.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: pending > 0
                      ? Colors.orange.shade50
                      : scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(
                      pending > 0 ? Icons.pending_actions : Icons.verified_outlined,
                      color: pending > 0 ? Colors.orange.shade800 : scheme.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        pending > 0
                            ? '$pending laporan menunggu validasi'
                            : 'Semua laporan sudah divalidasi',
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (reports.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 32),
                  child: EmptyStateView(
                    icon: Icons.assessment_outlined,
                    message: 'Belum ada laporan harian',
                  ),
                )
              else
                for (final report in reports)
                  _ReportCard(
                    report: report,
                    busy: provider.isValidating,
                    onValidate: () => _validate(context, report),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final DailyReportModel report;
  final bool busy;
  final VoidCallback onValidate;

  const _ReportCard({
    required this.report,
    required this.busy,
    required this.onValidate,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isToday = DateFormatter.isToday(report.date);
    final validated = report.isValidated;
    final badgeColor = validated ? Colors.green.shade700 : Colors.orange.shade800;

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
                        isToday ? 'Hari ini' : DateFormatter.weekdayLong(report.date),
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(DateFormatter.date(report.date), style: textTheme.bodySmall),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        validated ? Icons.verified : Icons.hourglass_top,
                        size: 14,
                        color: badgeColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        validated ? 'Divalidasi' : 'Menunggu',
                        style: TextStyle(
                          color: badgeColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Pendapatan', style: textTheme.bodySmall),
                      Text(
                        rupiah(report.revenue),
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Transaksi', style: textTheme.bodySmall),
                    Text(
                      '${report.transactionCount}',
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            _MethodRow(method: PaymentMethod.cash, amount: report.cashAmount),
            _MethodRow(method: PaymentMethod.qris, amount: report.qrisAmount),
            _MethodRow(method: PaymentMethod.debit, amount: report.debitAmount),
            const SizedBox(height: 12),
            if (validated)
              Row(
                children: [
                  Icon(Icons.verified_outlined, size: 18, color: badgeColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Divalidasi oleh ${report.validatedBy ?? '-'} • ${report.validatedAt == null ? '-' : DateFormatter.dateTime(report.validatedAt!)}',
                      style: textTheme.bodySmall,
                    ),
                  ),
                ],
              )
            else
              FilledButton.icon(
                onPressed: busy ? null : onValidate,
                icon: const Icon(Icons.fact_check_outlined),
                label: const Text('Validasi Laporan'),
              ),
          ],
        ),
      ),
    );
  }
}

class _MethodRow extends StatelessWidget {
  final PaymentMethod method;
  final int amount;

  const _MethodRow({required this.method, required this.amount});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(method.icon, size: 18, color: scheme.outline),
          const SizedBox(width: 10),
          Expanded(child: Text(method.label)),
          Text(rupiah(amount)),
        ],
      ),
    );
  }
}