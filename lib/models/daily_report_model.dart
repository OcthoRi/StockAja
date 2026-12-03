import '../core/utils/date_formatter.dart';

class DailyReportModel {
  final DateTime date;
  final int transactionCount;
  final int revenue;
  final int cashAmount;
  final int qrisAmount;
  final int debitAmount;
  final bool isValidated;
  final String? validatedBy;
  final DateTime? validatedAt;

  const DailyReportModel({
    required this.date,
    required this.transactionCount,
    required this.revenue,
    required this.cashAmount,
    required this.qrisAmount,
    required this.debitAmount,
    this.isValidated = false,
    this.validatedBy,
    this.validatedAt,
  });

  String get key => DateFormatter.compactStamp(date);

  DailyReportModel copyWith({
    bool? isValidated,
    String? validatedBy,
    DateTime? validatedAt,
  }) =>
      DailyReportModel(
        date: date,
        transactionCount: transactionCount,
        revenue: revenue,
        cashAmount: cashAmount,
        qrisAmount: qrisAmount,
        debitAmount: debitAmount,
        isValidated: isValidated ?? this.isValidated,
        validatedBy: validatedBy ?? this.validatedBy,
        validatedAt: validatedAt ?? this.validatedAt,
      );
}

class TopProductModel {
  final String name;
  final int qty;

  const TopProductModel({required this.name, required this.qty});
}