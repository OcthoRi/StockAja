import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/stock_status_helper.dart';
import '../../models/daily_report_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/report_provider.dart';
import '../../providers/restock_provider.dart';
import '../../widgets/common/empty_state_view.dart';
import '../../widgets/manager/kpi_card.dart';
import '../../widgets/manager/low_stock_alert_card.dart';
import '../../widgets/manager/stock_distribution_card.dart';
import '../chatbot/chatbot_screen.dart';

class ManagerDashboardScreen extends StatelessWidget {
  final VoidCallback onOpenRestock;

  const ManagerDashboardScreen({super.key, required this.onOpenRestock});

  String greeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat pagi';
    if (hour < 15) return 'Selamat siang';
    if (hour < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  Future<void> refresh(BuildContext context) async {
    await Future.wait([
      context.read<ProductProvider>().loadProducts(),
      context.read<ReportProvider>().load(),
      context.read<RestockProvider>().load(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final reportProvider = context.watch<ReportProvider>();
    final restock = context.watch<RestockProvider>();
    final user = context.watch<AuthProvider>().user;
    final products = productProvider.products;

    DailyReportModel? today;
    for (final report in reportProvider.reports) {
      if (DateFormatter.isToday(report.date)) {
        today = report;
        break;
      }
    }

    final now = DateTime.now();
    final dateText = '${DateFormatter.weekdayLong(now)}, ${DateFormatter.date(now)}';

    Widget body;
    if (productProvider.isLoading && products.isEmpty) {
      body = const Padding(
        padding: EdgeInsets.only(top: 64),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (products.isEmpty) {
      body = const Padding(
        padding: EdgeInsets.only(top: 48),
        child: EmptyStateView(
          icon: Icons.inventory_2_outlined,
          message: 'Data produk belum tersedia',
        ),
      );
    } else {
      final assetValue = products.fold<int>(
        0,
        (sum, product) => sum + product.price * product.stock,
      );
      final totalUnits = products.fold<int>(0, (sum, product) => sum + product.stock);
      final categoryCount = products.map((product) => product.category).toSet().length;
      final lowCount = products
          .where((product) => StockStatusHelper.of(product.stock) == StockStatus.low)
          .length;
      final emptyCount = products.where((product) => product.stock <= 0).length;
      final criticalCount = lowCount + emptyCount;

      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _SectionTitle('Ringkasan Utama'),
          GridView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: 132,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            children: [
              KpiCard(
                icon: Icons.account_balance_wallet_outlined,
                label: 'Total Aset Stok',
                value: rupiahCompact(assetValue),
                caption: '${thousands(totalUnits)} unit tersimpan',
                color: AppColors.primary,
              ),
              KpiCard(
                icon: Icons.receipt_long_outlined,
                label: 'Transaksi Hari Ini',
                value: today == null ? '-' : '${today.transactionCount}',
                caption: today == null
                    ? 'Memuat data...'
                    : 'Omzet ${rupiahCompact(today.revenue)}',
                color: AppColors.success,
              ),
              KpiCard(
                icon: Icons.category_outlined,
                label: 'Jenis Produk',
                value: '${products.length}',
                caption: '$categoryCount kategori',
                color: const Color(0xFF7C3AED),
              ),
              KpiCard(
                icon: Icons.warning_amber_rounded,
                label: 'Peringatan Stok Kritis',
                value: '$criticalCount',
                caption: '$lowCount menipis • $emptyCount habis',
                color: criticalCount > 0 ? AppColors.danger : AppColors.success,
              ),
            ],
          ),
          const SizedBox(height: 8),
          const _SectionTitle('Kondisi Stok'),
          StockDistributionCard(products: products),
          const SizedBox(height: 8),
          const _SectionTitle('Perlu Tindakan'),
          LowStockAlertCard(
            products: products,
            hasPendingRestock: restock.hasPendingFor,
            onManage: onOpenRestock,
          ),
        ],
      );
    }

    return ColoredBox(
      color: AppColors.background,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: RefreshIndicator(
            onRefresh: () => refresh(context),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                _DashboardHeader(
                  greeting: greeting(),
                  name: user?.name ?? 'Manager',
                  dateText: dateText,
                  pendingRestock: restock.pendingCount,
                  pendingReports: reportProvider.pendingValidationCount,
                  onOpenChatbot: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const ChatbotScreen()),
                  ),
                ),
                const SizedBox(height: 8),
                body,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  final String greeting;
  final String name;
  final String dateText;
  final int pendingRestock;
  final int pendingReports;
  final VoidCallback onOpenChatbot;

  const _DashboardHeader({
    required this.greeting,
    required this.name,
    required this.dateText,
    required this.pendingRestock,
    required this.pendingReports,
    required this.onOpenChatbot,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryLight],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      greeting,
                      style: const TextStyle(fontSize: 13, color: Colors.white70),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Material(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: onOpenChatbot,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.smart_toy_outlined, color: Colors.white, size: 20),
                        SizedBox(width: 6),
                        Text(
                          'Asisten',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              const _HeaderPill(
                icon: Icons.workspace_premium_outlined,
                text: 'Manager',
              ),
              _HeaderPill(icon: Icons.calendar_today_outlined, text: dateText),
              if (pendingRestock > 0)
                _HeaderPill(
                  icon: Icons.assignment_outlined,
                  text: '$pendingRestock restock menunggu',
                  highlight: true,
                ),
              if (pendingReports > 0)
                _HeaderPill(
                  icon: Icons.fact_check_outlined,
                  text: '$pendingReports laporan belum valid',
                  highlight: true,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderPill extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool highlight;

  const _HeaderPill({
    required this.icon,
    required this.text,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: highlight
            ? Colors.white
            : Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: highlight ? AppColors.primary : Colors.white,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: highlight ? AppColors.primary : Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 12, 2, 10),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.3,
          color: AppColors.textMuted,
        ),
      ),
    );
  }
}