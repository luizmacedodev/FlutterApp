import 'package:fluxo_caixa/features/transaction/models/transaction.dart';
import 'package:fluxo_caixa/features/transaction/repositories/transaction_repository.dart';
import 'package:fluxo_caixa/features/transaction/services/transaction_service.dart';

class DashboardSummary {
  final int totalBalanceCents;
  final int monthlyIncomeCents;
  final int monthlyExpenseCents;
  final int monthlyBalanceCents;
  final List<Transaction> recentTransactions;

  const DashboardSummary({
    required this.totalBalanceCents,
    required this.monthlyIncomeCents,
    required this.monthlyExpenseCents,
    required this.monthlyBalanceCents,
    required this.recentTransactions,
  });
}

class DashboardService {
  final TransactionRepository _repository;

  DashboardService({TransactionRepository? repository})
      : _repository = repository ?? TransactionRepository();

  /// Builds the dashboard summary for a given month.
  Future<DashboardSummary> getSummary({
    required int year,
    required int month,
    int recentLimit = 5,
  }) async {
    final allTransactions = await _repository.getAll();
    final totalBalance = TransactionService.calculateBalance(allTransactions);

    final monthStart = DateTime(year, month);
    final monthEnd = DateTime(year, month + 1, 0, 23, 59, 59);
    final monthlyTransactions = await _repository.getByDateRange(
      monthStart,
      monthEnd,
    );

    final monthlyIncome =
        TransactionService.calculateTotalIncome(monthlyTransactions);
    final monthlyExpense =
        TransactionService.calculateTotalExpenses(monthlyTransactions);

    final recent = await _repository.getRecent(recentLimit);

    return DashboardSummary(
      totalBalanceCents: totalBalance,
      monthlyIncomeCents: monthlyIncome,
      monthlyExpenseCents: monthlyExpense,
      monthlyBalanceCents: monthlyIncome - monthlyExpense,
      recentTransactions: recent,
    );
  }
}

