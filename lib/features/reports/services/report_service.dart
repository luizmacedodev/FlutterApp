import 'package:fluxo_caixa/features/category/models/category.dart';
import 'package:fluxo_caixa/features/transaction/models/transaction.dart';
import 'package:fluxo_caixa/features/transaction/repositories/transaction_repository.dart';
import 'package:fluxo_caixa/features/transaction/services/transaction_service.dart';

class CategoryTotal {
  final TransactionCategory category;
  final int totalCents;
  final double percentage;

  const CategoryTotal({
    required this.category,
    required this.totalCents,
    required this.percentage,
  });
}

class MonthlyTotal {
  final int year;
  final int month;
  final int incomeCents;
  final int expenseCents;

  const MonthlyTotal({
    required this.year,
    required this.month,
    required this.incomeCents,
    required this.expenseCents,
  });

  int get balanceCents => incomeCents - expenseCents;
}

class ReportData {
  final int totalIncomeCents;
  final int totalExpenseCents;
  final List<CategoryTotal> expensesByCategory;
  final List<CategoryTotal> incomeByCategory;

  const ReportData({
    required this.totalIncomeCents,
    required this.totalExpenseCents,
    required this.expensesByCategory,
    required this.incomeByCategory,
  });

  int get balanceCents => totalIncomeCents - totalExpenseCents;
}

class ReportService {
  final TransactionRepository _repository;

  ReportService({TransactionRepository? repository})
      : _repository = repository ?? TransactionRepository();

  /// Generates a report for the given period.
  Future<ReportData> getReport(DateTime start, DateTime end) async {
    final transactions = await _repository.getByDateRange(start, end);

    final totalIncome = TransactionService.calculateTotalIncome(transactions);
    final totalExpense =
        TransactionService.calculateTotalExpenses(transactions);

    final expensesByCategory = _groupByCategory(
      transactions.where((t) => t.type.isExpense).toList(),
    );
    final incomeByCategory = _groupByCategory(
      transactions.where((t) => t.type.isIncome).toList(),
    );

    return ReportData(
      totalIncomeCents: totalIncome,
      totalExpenseCents: totalExpense,
      expensesByCategory: expensesByCategory,
      incomeByCategory: incomeByCategory,
    );
  }

  /// Generates monthly income/expense totals for the last N months.
  Future<List<MonthlyTotal>> getMonthlyTotals(int months) async {
    final now = DateTime.now();
    final results = <MonthlyTotal>[];

    for (int i = months - 1; i >= 0; i--) {
      final date = DateTime(now.year, now.month - i);
      final start = DateTime(date.year, date.month);
      final end = DateTime(date.year, date.month + 1, 0, 23, 59, 59);

      final transactions = await _repository.getByDateRange(start, end);
      results.add(MonthlyTotal(
        year: date.year,
        month: date.month,
        incomeCents: TransactionService.calculateTotalIncome(transactions),
        expenseCents: TransactionService.calculateTotalExpenses(transactions),
      ));
    }

    return results;
  }

  List<CategoryTotal> _groupByCategory(List<Transaction> transactions) {
    if (transactions.isEmpty) return [];

    final totals = <TransactionCategory, int>{};
    int grandTotal = 0;

    for (final t in transactions) {
      totals[t.category] = (totals[t.category] ?? 0) + t.amountCents;
      grandTotal += t.amountCents;
    }

    final result = totals.entries
        .map((e) => CategoryTotal(
              category: e.key,
              totalCents: e.value,
              percentage: grandTotal > 0 ? e.value / grandTotal : 0,
            ))
        .toList();

    result.sort((a, b) => b.totalCents.compareTo(a.totalCents));
    return result;
  }
}

