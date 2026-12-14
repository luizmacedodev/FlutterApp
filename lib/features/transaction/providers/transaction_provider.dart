import 'package:flutter/foundation.dart';
import 'package:fluxo_caixa/features/category/models/category.dart';
import 'package:fluxo_caixa/features/dashboard/services/dashboard_service.dart';
import 'package:fluxo_caixa/features/reports/services/report_service.dart';
import 'package:fluxo_caixa/features/transaction/models/transaction.dart';
import 'package:fluxo_caixa/features/transaction/models/transaction_type.dart';
import 'package:fluxo_caixa/features/transaction/repositories/transaction_repository.dart';
import 'package:fluxo_caixa/features/transaction/services/transaction_service.dart';

class TransactionProvider extends ChangeNotifier {
  String? _userId;
  TransactionRepository _repository;
  TransactionService _transactionService;
  DashboardService _dashboardService;
  ReportService _reportService;

  TransactionProvider({String? userId})
      : _userId = userId,
        _repository = TransactionRepository(userId: userId),
        _transactionService = TransactionService(
          repository: TransactionRepository(userId: userId),
        ),
        _dashboardService = DashboardService(
          repository: TransactionRepository(userId: userId),
        ),
        _reportService = ReportService(
          repository: TransactionRepository(userId: userId),
        );

  void updateUserId(String? newUserId) {
    if (_userId == newUserId) return;
    _userId = newUserId;
    _repository = TransactionRepository(userId: _userId);
    _transactionService = TransactionService(repository: _repository);
    _dashboardService = DashboardService(repository: _repository);
    _reportService = ReportService(repository: _repository);

    if (_userId != null && _userId!.isNotEmpty) {
      refreshAll();
    } else {
      _allTransactions = [];
      _dashboardSummary = null;
      _currentReport = null;
      _monthlyTotals = [];
      notifyListeners();
    }
  }

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  DashboardSummary? _dashboardSummary;
  DashboardSummary? get dashboardSummary => _dashboardSummary;

  List<Transaction> _allTransactions = [];
  List<Transaction> get allTransactions => _allTransactions;

  ReportData? _currentReport;
  ReportData? get currentReport => _currentReport;

  List<MonthlyTotal> _monthlyTotals = [];
  List<MonthlyTotal> get monthlyTotals => _monthlyTotals;

  DateTime _selectedMonth = DateTime.now();
  DateTime get selectedMonth => _selectedMonth;

  Future<void> init() async {
    if (_userId != null && _userId!.isNotEmpty) {
      await refreshAll();
    }
  }

  Future<void> refreshAll() async {
    if (_userId == null || _userId!.isEmpty) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.wait([
        loadDashboardSummary(),
        loadAllTransactions(),
        loadReportForCurrentMonth(),
        loadMonthlyTotals(),
      ]);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadDashboardSummary() async {
    if (_userId == null || _userId!.isEmpty) return;
    _dashboardSummary = await _dashboardService.getSummary(
      year: _selectedMonth.year,
      month: _selectedMonth.month,
    );
  }

  Future<void> loadAllTransactions() async {
    if (_userId == null || _userId!.isEmpty) return;
    _allTransactions = await _transactionService.getAll();
  }

  Future<void> loadReportForCurrentMonth() async {
    if (_userId == null || _userId!.isEmpty) return;
    final start = DateTime(_selectedMonth.year, _selectedMonth.month);
    final end = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0, 23, 59, 59);
    _currentReport = await _reportService.getReport(start, end);
  }

  Future<void> loadMonthlyTotals({int months = 6}) async {
    if (_userId == null || _userId!.isEmpty) return;
    _monthlyTotals = await _reportService.getMonthlyTotals(months);
  }

  void setSelectedMonth(DateTime date) {
    _selectedMonth = DateTime(date.year, date.month);
    refreshAll();
  }

  Future<void> addTransaction({
    required String description,
    required int amountCents,
    required TransactionType type,
    required TransactionCategory category,
    required DateTime date,
  }) async {
    if (_userId == null || _userId!.isEmpty) {
      throw StateError('Usuário não autenticado.');
    }
    await _transactionService.create(
      userId: _userId!,
      description: description,
      amountCents: amountCents,
      type: type,
      category: category,
      date: date,
    );
    await refreshAll();
  }

  Future<void> updateTransaction({
    required String id,
    required String description,
    required int amountCents,
    required TransactionType type,
    required TransactionCategory category,
    required DateTime date,
  }) async {
    if (_userId == null || _userId!.isEmpty) {
      throw StateError('Usuário não autenticado.');
    }
    await _transactionService.update(
      id: id,
      userId: _userId!,
      description: description,
      amountCents: amountCents,
      type: type,
      category: category,
      date: date,
    );
    await refreshAll();
  }

  Future<void> deleteTransaction(String id) async {
    await _transactionService.delete(id);
    await refreshAll();
  }
}
