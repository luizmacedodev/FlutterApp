import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fluxo_caixa/core/theme/app_colors.dart';
import 'package:fluxo_caixa/core/utils/date_formatter.dart';
import 'package:fluxo_caixa/features/dashboard/screens/widgets/balance_card.dart';
import 'package:fluxo_caixa/features/dashboard/screens/widgets/recent_transactions.dart';
import 'package:fluxo_caixa/features/dashboard/screens/widgets/summary_card.dart';
import 'package:fluxo_caixa/features/reports/screens/reports_screen.dart';
import 'package:fluxo_caixa/features/transaction/providers/transaction_provider.dart';
import 'package:fluxo_caixa/features/transaction/screens/transaction_form_screen.dart';
import 'package:fluxo_caixa/features/transaction/screens/transaction_list_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TransactionProvider>().init();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final summary = provider.dashboardSummary;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ShaderMask(
              shaderCallback: (bounds) => AppColors.viceCityGradient.createShader(bounds),
              child: const Text(
                'FLUXO DE CAIXA',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart, color: AppColors.tropicalTeal),
            tooltip: 'Ver Gráficos e Relatórios',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ReportsScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.neonPink),
            tooltip: 'Atualizar',
            onPressed: () => provider.refreshAll(),
          ),
        ],
      ),
      body: provider.isLoading && summary == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => provider.refreshAll(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          DateFormatter.formatMonthYear(provider.selectedMonth),
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.calendar_month_outlined,
                            color: AppColors.tropicalTeal,
                          ),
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
                    const SizedBox(height: 12),
                    BalanceCard(
                      totalBalanceCents: summary?.totalBalanceCents ?? 0,
                    ),
                    const SizedBox(height: 12),
                    SummaryCard(
                      incomeCents: summary?.monthlyIncomeCents ?? 0,
                      expenseCents: summary?.monthlyExpenseCents ?? 0,
                    ),
                    const SizedBox(height: 20),
                    RecentTransactions(
                      transactions: summary?.recentTransactions ?? [],
                      onSeeAll: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const TransactionListScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const TransactionFormScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
