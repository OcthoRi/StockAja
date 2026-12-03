import '../core/utils/date_formatter.dart';
import '../models/daily_report_model.dart';
import '../models/transaction_model.dart';
import 'transaction_service.dart';

class ReportException implements Exception {
  final String message;

  const ReportException(this.message);
}

class ReportService {
  static const List<int> _seedRevenue = [
    1850000,
    2120000,
    1640000,
    2480000,
    2910000,
    2230000,
  ];

  static const List<int> _seedCount = [48, 55, 41, 62, 74, 58];

  static const Map<String, int> _seedTopProducts = {
    'Indomie Goreng': 182,
    'Aqua 600 ml': 146,
    'Kopi Kapal Api': 97,
    'Susu UHT 1 L': 58,
    'Minyak Goreng 1 L': 52,
    'Gula Pasir 1 kg': 44,
    'Beras Premium 5 kg': 41,
    'Sabun Mandi': 37,
  };

  final TransactionService _transactionService;
  final List<DailyReportModel> _history;
  String? _todayValidatedBy;
  DateTime? _todayValidatedAt;

  ReportService({required TransactionService transactionService})
      : _transactionService = transactionService,
        _history = _buildHistory();

  static List<DailyReportModel> _buildHistory() {
    final now = DateTime.now();
    final reports = <DailyReportModel>[];
    for (var i = 0; i < _seedRevenue.length; i++) {
      final daysAgo = _seedRevenue.length - i;
      final date = DateTime(now.year, now.month, now.day - daysAgo);
      final revenue = _seedRevenue[i];
      final cash = (revenue * 0.35 / 1000).round() * 1000;
      final qris = (revenue * 0.45 / 1000).round() * 1000;
      final validated = i < 4;
      reports.add(
        DailyReportModel(
          date: date,
          transactionCount: _seedCount[i],
          revenue: revenue,
          cashAmount: cash,
          qrisAmount: qris,
          debitAmount: revenue - cash - qris,
          isValidated: validated,
          validatedBy: validated ? 'Andi Pratama' : null,
          validatedAt: validated
              ? DateTime(date.year, date.month, date.day + 1, 9, 15)
              : null,
        ),
      );
    }
    return reports;
  }

  Future<List<DailyReportModel>> fetchReports() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final transactions = await _transactionService.fetchAll();
    final todays = transactions
        .where((transaction) => DateFormatter.isToday(transaction.createdAt))
        .toList();

    int sumBy(PaymentMethod method) => todays
        .where((transaction) => transaction.paymentMethod == method)
        .fold(0, (sum, transaction) => sum + transaction.total);

    final now = DateTime.now();
    final today = DailyReportModel(
      date: DateTime(now.year, now.month, now.day),
      transactionCount: todays.length,
      revenue: todays.fold(0, (sum, transaction) => sum + transaction.total),
      cashAmount: sumBy(PaymentMethod.cash),
      qrisAmount: sumBy(PaymentMethod.qris),
      debitAmount: sumBy(PaymentMethod.debit),
      isValidated: _todayValidatedAt != null,
      validatedBy: _todayValidatedBy,
      validatedAt: _todayValidatedAt,
    );
    return [today, ..._history.reversed];
  }

  Future<List<TopProductModel>> fetchTopProducts() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final transactions = await _transactionService.fetchAll();
    final totals = Map<String, int>.of(_seedTopProducts);
    for (final transaction in transactions) {
      if (!DateFormatter.isToday(transaction.createdAt)) continue;
      for (final item in transaction.items) {
        totals[item.name] = (totals[item.name] ?? 0) + item.qty;
      }
    }
    final sorted = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted
        .take(5)
        .map((entry) => TopProductModel(name: entry.key, qty: entry.value))
        .toList();
  }

  Future<void> validate({required String key, required String validator}) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final todayKey = DateFormatter.compactStamp(DateTime.now());
    if (key == todayKey) {
      if (_todayValidatedAt != null) {
        throw const ReportException('Laporan sudah divalidasi');
      }
      _todayValidatedBy = validator;
      _todayValidatedAt = DateTime.now();
      return;
    }
    final index = _history.indexWhere((report) => report.key == key);
    if (index == -1) {
      throw const ReportException('Laporan tidak ditemukan');
    }
    if (_history[index].isValidated) {
      throw const ReportException('Laporan sudah divalidasi');
    }
    _history[index] = _history[index].copyWith(
      isValidated: true,
      validatedBy: validator,
      validatedAt: DateTime.now(),
    );
  }
}