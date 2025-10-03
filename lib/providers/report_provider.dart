import 'package:flutter/foundation.dart';
import '../services/api_service.dart';

class ReportProvider with ChangeNotifier {
  final ApiService _apiService;

  Map<String, dynamic>? _dailyReport;
  Map<String, dynamic>? _weeklyReport;
  Map<String, dynamic>? _summaryReport;
  bool _isLoading = false;
  String? _error;

  ReportProvider(this._apiService);

  Map<String, dynamic>? get dailyReport => _dailyReport;
  Map<String, dynamic>? get weeklyReport => _weeklyReport;
  Map<String, dynamic>? get summaryReport => _summaryReport;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadDailyReport({String? date}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.getDailyReportWithDate(date ?? DateTime.now().toIso8601String().split('T')[0]);
      _dailyReport = response;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadWeeklyReport({String? weekStart}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.getWeeklyReportWithWeekStart(weekStart ?? DateTime.now().toIso8601String().split('T')[0]);
      _weeklyReport = response;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadSummaryReport() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.getSummaryReport();
      _summaryReport = response;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Daily report getters
  int get todayOrders => _dailyReport?['summary']?['total_orders'] ?? 0;
  double get todaySales => (_dailyReport?['summary']?['total_sales'] ?? 0).toDouble();
  double get todayTax => (_dailyReport?['summary']?['total_tax'] ?? 0).toDouble();
  int get todayCompleted => _dailyReport?['summary']?['completed_orders'] ?? 0;
  int get todayPending => _dailyReport?['summary']?['pending_orders'] ?? 0;
  int get todayCancelled => _dailyReport?['summary']?['cancelled_orders'] ?? 0;

  List<Map<String, dynamic>> get todayTopProducts {
    return List<Map<String, dynamic>>.from(
      _dailyReport?['top_products'] ?? []
    );
  }

  Map<String, dynamic> get todayPaymentMethods {
    return Map<String, dynamic>.from(
      _dailyReport?['payment_methods'] ?? {}
    );
  }

  // Weekly report getters
  int get weekOrders => _weeklyReport?['summary']?['total_orders'] ?? 0;
  double get weekSales => (_weeklyReport?['summary']?['total_sales'] ?? 0).toDouble();
  double get weekTax => (_weeklyReport?['summary']?['total_tax'] ?? 0).toDouble();
  double get weekAverageDaily => (_weeklyReport?['summary']?['average_daily_sales'] ?? 0).toDouble();

  Map<String, dynamic> get weekDailyBreakdown {
    return Map<String, dynamic>.from(
      _weeklyReport?['daily_breakdown'] ?? {}
    );
  }

  List<Map<String, dynamic>> get weekTopProducts {
    return List<Map<String, dynamic>>.from(
      _weeklyReport?['top_products'] ?? []
    );
  }

  List<Map<String, dynamic>> get weekCategoryBreakdown {
    return List<Map<String, dynamic>>.from(
      _weeklyReport?['category_breakdown'] ?? []
    );
  }

  // Summary report getters
  int get todayOrdersSummary => _summaryReport?['today']?['orders'] ?? 0;
  double get todaySalesSummary => (_summaryReport?['today']?['sales'] ?? 0).toDouble();
  int get todayCompletedSummary => _summaryReport?['today']?['completed'] ?? 0;
  double get yesterdaySales => (_summaryReport?['yesterday']?['sales'] ?? 0).toDouble();
  double get salesChangePercent => (_summaryReport?['change']?['sales_percent'] ?? 0).toDouble();

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<void> refreshAllReports() async {
    await Future.wait([
      loadSummaryReport(),
      loadDailyReport(),
      loadWeeklyReport(),
    ]);
  }
}
