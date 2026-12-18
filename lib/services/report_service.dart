import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../core/network/firebase_error.dart';
import '../core/utils/date_formatter.dart';
import '../models/daily_report_model.dart';
import '../models/transaction_model.dart';
import 'transaction_service.dart';

class ReportException implements Exception {
  final String message;

  const ReportException(this.message);
}

class _Validation {
  final String by;
  final DateTime at;

  const _Validation(this.by, this.at);
}

class ReportService {
  static const int windowDays = 7;

  final TransactionService _transactionService;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  ReportService({required TransactionService transactionService})
      : _transactionService = transactionService;

  DateTime _windowStart() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day - (windowDays - 1));
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Future<Map<String, _Validation>> _fetchValidations() async {
    final snapshot = await _db.collection('report_validations').get();
    final result = <String, _Validation>{};
    for (final doc in snapshot.docs) {
      final data = doc.data();
      final at = data['validatedAt'];
      result[doc.id] = _Validation(
        data['validatedBy'] as String? ?? '-',
        at is Timestamp ? at.toDate() : DateTime.now(),
      );
    }
    return result;
  }

  Future<List<DailyReportModel>> fetchReports() async {
    try {
      final transactions = await _transactionService.fetchSince(_windowStart());
      final validations = await _fetchValidations();
      final now = DateTime.now();
      final reports = <DailyReportModel>[];

      for (var i = 0; i < windowDays; i++) {
        final date = DateTime(now.year, now.month, now.day - i);
        final dayTransactions = transactions
            .where((transaction) => _sameDay(transaction.createdAt, date))
            .toList();

        int sumBy(PaymentMethod method) => dayTransactions
            .where((transaction) => transaction.paymentMethod == method)
            .fold(0, (sum, transaction) => sum + transaction.total);

        final key = DateFormatter.compactStamp(date);
        final validation = validations[key];
        final empty = dayTransactions.isEmpty;

        reports.add(
          DailyReportModel(
            date: date,
            transactionCount: dayTransactions.length,
            revenue: dayTransactions.fold(
              0,
              (sum, transaction) => sum + transaction.total,
            ),
            cashAmount: sumBy(PaymentMethod.cash),
            qrisAmount: sumBy(PaymentMethod.qris),
            debitAmount: sumBy(PaymentMethod.debit),
            isValidated: validation != null || empty,
            validatedBy: validation?.by ?? (empty ? 'Sistem (tanpa transaksi)' : null),
            validatedAt: validation?.at ?? (empty ? date : null),
          ),
        );
      }
      return reports;
    } on FirebaseException catch (error) {
      throw ReportException(firebaseMessage(error));
    }
  }

  Future<List<TopProductModel>> fetchTopProducts() async {
    try {
      final transactions = await _transactionService.fetchSince(_windowStart());
      final totals = <String, int>{};
      for (final transaction in transactions) {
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
    } on FirebaseException catch (error) {
      throw ReportException(firebaseMessage(error));
    }
  }

  Future<void> validate({required String key, required String validator}) async {
    final ref = _db.collection('report_validations').doc(key);
    try {
      await _db.runTransaction((transaction) async {
        final snapshot = await transaction.get(ref);
        if (snapshot.exists) {
          throw const ReportException('Laporan sudah divalidasi');
        }
        transaction.set(ref, {
          'validatedBy': validator,
          'validatedAt': Timestamp.now(),
        });
      });
    } on FirebaseException catch (error) {
      throw ReportException(firebaseMessage(error));
    }
  }
}