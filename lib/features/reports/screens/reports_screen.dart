import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fluxo_caixa/core/utils/currency_formatter.dart';
import 'package:fluxo_caixa/core/utils/date_formatter.dart';
import 'package:fluxo_caixa/features/reports/screens/widgets/category_chart.dart';
import 'package:fluxo_caixa/features/reports/screens/widgets/expense_chart.dart';
import 'package:fluxo_caixa/features/transaction/providers/transaction_provider.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final report = provider.currentReport;
    final monthlyTotals = provider.monthlyTotals;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Relatórios Financeiros'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month_outlined),
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: provider.selectedMonth,
                firstDate: DateTime(2020),
                lastDate: DateTime(2035),
              );
              if (picked != null) {
                provider.setSelectedMonth(picked);
              }
            },
          ),
        ],
      ),
      body: provider.isLoading && report == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => provider.refreshAll(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Resumo de ${DateFormatter.formatMonthYear(provider.selectedMonth)}',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Column(
                              children: [
                                const Text(
                                  'Receitas',
                                  style: TextStyle(fontSize: 12),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  CurrencyFormatter.format(
                                    report?.totalIncomeCents ?? 0,
                                  ),
                                  style: const TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              children: [
                                const Text(
                                  'Despesas',
                                  style: TextStyle(fontSize: 12),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  CurrencyFormatter.format(
                                    report?.totalExpenseCents ?? 0,
                                  ),
                                  style: const TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              children: [
                                const Text(
                                  'Saldo',
                                  style: TextStyle(fontSize: 12),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  CurrencyFormatter.format(
                                    report?.balanceCents ?? 0,
                                  ),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: (report?.balanceCents ?? 0) >= 0
                                        ? Colors.green
                                        : Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ExpenseChart(monthlyTotals: monthlyTotals),
                    const SizedBox(height: 16),
                    CategoryChart(
                      title: 'Maiores Despesas por Categoria',
                      categories: report?.expensesByCategory ?? [],
                    ),
                    const SizedBox(height: 16),
                    CategoryChart(
                      title: 'Receitas por Categoria',
                      categories: report?.incomeByCategory ?? [],
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

