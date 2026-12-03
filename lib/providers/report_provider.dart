import 'package:flutter/foundation.dart';

import '../models/daily_report_model.dart';
import '../services/report_service.dart';

class ReportProvider extends ChangeNotifier {
  final ReportService _reportService;

  List<DailyReportModel> _reports = const [];
  List<TopProductModel> _topProducts = const [];
  bool _isLoading = false;
  bool _isValidating = false;

  ReportProvider({required ReportService reportService})
      : _reportService = reportService;

  List<DailyReportModel> get reports => _reports;
  List<TopProductModel> get topProducts => _topProducts;
  bool get isLoading => _isLoading;
  bool get isValidating => _isValidating;

  List<DailyReportModel> get weeklyReports =>
      _reports.take(7).toList().reversed.toList();

  int get weeklyRevenue =>
      weeklyReports.fold(0, (sum, report) => sum + report.revenue);

  int get weeklyTransactions =>
      weeklyReports.fold(0, (sum, report) => sum + report.transactionCount);

  int get averageDailyRevenue {
    final count = weeklyReports.length;
    return count == 0 ? 0 : (weeklyRevenue / count).round();
  }

  int get pendingValidationCount =>
      _reports.where((report) => !report.isValidated).length;

  Future<void> load() async {
    if (_isLoading) return;
    _isLoading = true;
    notifyListeners();
    try {
      _reports = await _reportService.fetchReports();
      _topProducts = await _reportService.fetchTopProducts();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> validate(String key, String validator) async {
    _isValidating = true;
    notifyListeners();
    try {
      await _reportService.validate(key: key, validator: validator);
      _reports = await _reportService.fetchReports();
    } finally {
      _isValidating = false;
      notifyListeners();
    }
  }
}