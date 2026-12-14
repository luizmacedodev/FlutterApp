import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fluxo_caixa/core/theme/app_colors.dart';
import 'package:fluxo_caixa/core/utils/currency_formatter.dart';
import 'package:fluxo_caixa/features/bills/providers/bill_provider.dart';
import 'package:fluxo_caixa/features/transaction/providers/transaction_provider.dart';

class SimulatorScreen extends StatefulWidget {
  const SimulatorScreen({super.key});

  @override
  State<SimulatorScreen> createState() => _SimulatorScreenState();
}

class _SimulatorScreenState extends State<SimulatorScreen> {
  final _expenseAmountController = TextEditingController(text: '350,00');
  int _installments = 1;
  final double _monthlyIncome = 3500.0;

  @override
  void dispose() {
    _expenseAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transactionProvider = context.watch<TransactionProvider>();
    final billProvider = context.watch<BillProvider>();

    final currentBalanceCents =
        transactionProvider.dashboardSummary?.totalBalanceCents ?? 0;
    final monthlyExpenseCents =
        transactionProvider.dashboardSummary?.monthlyExpenseCents ?? 0;
    final pendingBillsCents = billProvider.totalPendingCents;

    // Valor da simulação digitado
    final simulatedExpenseCents =
        CurrencyFormatter.tryParseToCents(_expenseAmountController.text) ?? 0;
    final installmentValueCents = _installments > 0
        ? (simulatedExpenseCents / _installments).round()
        : simulatedExpenseCents;

    // Saldo após a compra imediata
    final balanceAfterExpense = currentBalanceCents - simulatedExpenseCents;

    // Impacto no mês considerando gastos atuais + contas pendentes + parcela/compra
    final totalProjectedMonthExpense =
        monthlyExpenseCents + pendingBillsCents + installmentValueCents;

    final incomeInCents = (_monthlyIncome * 100).round();
    final remainingBudget = incomeInCents - totalProjectedMonthExpense;
    final budgetUsagePercent = incomeInCents > 0
        ? (totalProjectedMonthExpense / incomeInCents).clamp(0.0, 1.5)
        : 1.0;

    Color statusColor = AppColors.tropicalTeal;
    String statusLabel = 'Compra Tranquila';
    String statusDesc = 'Este gasto cabe no seu saldo sem comprometer suas contas.';

    if (balanceAfterExpense < 0 || budgetUsagePercent > 1.0) {
      statusColor = AppColors.neonPink;
      statusLabel = 'Alerta: Risco Financeiro!';
      statusDesc = 'Este gasto deixará seu saldo negativo ou estourará sua renda do mês!';
    } else if (budgetUsagePercent > 0.8) {
      statusColor = AppColors.sunYellow;
      statusLabel = 'Atenção ao Orçamento';
      statusDesc = 'Você comprometerá mais de 80% da sua renda projetada.';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Simulador Vice City'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Card Principal de Simulação
            Container(
              decoration: BoxDecoration(
                gradient: AppColors.sunsetGradient,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.neonPink.withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.auto_graph, color: Colors.white, size: 22),
                      SizedBox(width: 8),
                      Text(
                        'Simulador de Impacto',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Simule uma compra ou despesa antes de realizá-la para ver o impacto no seu saldo e contas do mês.',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Saldo Atual Disponível:',
                        style: TextStyle(color: Colors.white70),
                      ),
                      Text(
                        CurrencyFormatter.format(currentBalanceCents),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Contas Pendentes a Vencer:',
                        style: TextStyle(color: Colors.white70),
                      ),
                      Text(
                        CurrencyFormatter.format(pendingBillsCents),
                        style: const TextStyle(
                          color: AppColors.sunYellow,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Parâmetros da Simulação
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Qual valor deseja simular?',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AppColors.tropicalTeal,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _expenseAmountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Valor da Compra (R\$)',
                        prefixIcon: Icon(Icons.shopping_bag_outlined),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Número de Parcelas:',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          _installments == 1 ? 'À vista (1x)' : '$_installments x',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.neonPink,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: _installments.toDouble(),
                      min: 1,
                      max: 12,
                      divisions: 11,
                      activeColor: AppColors.neonPink,
                      inactiveColor: AppColors.electricPurple.withValues(alpha: 0.3),
                      label: '$_installments x',
                      onChanged: (val) {
                        setState(() => _installments = val.round());
                      },
                    ),
                    if (_installments > 1)
                      Text(
                        'Valor de cada parcela: ${CurrencyFormatter.format(installmentValueCents)} / mês',
                        style: const TextStyle(fontSize: 13, color: Colors.grey),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Resultado do Termômetro
            Card(
              color: statusColor.withValues(alpha: 0.1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: statusColor, width: 1.5),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.shield_outlined, color: statusColor, size: 24),
                        const SizedBox(width: 8),
                        Text(
                          statusLabel,
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      statusDesc,
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 16),
                    LinearProgressIndicator(
                      value: budgetUsagePercent.clamp(0.0, 1.0),
                      backgroundColor: Colors.white12,
                      color: statusColor,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Saldo Após a Compra:'),
                        Text(
                          CurrencyFormatter.format(balanceAfterExpense),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: balanceAfterExpense >= 0
                                ? AppColors.tropicalTeal
                                : AppColors.neonPink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Sobra Estimada no Fim do Mês:'),
                        Text(
                          CurrencyFormatter.format(remainingBudget),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: remainingBudget >= 0
                                ? Colors.white
                                : AppColors.neonPink,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Projeção Futura de Economia
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Projeção de Economia',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AppColors.tropicalTeal,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Se você economizar o valor desta simulação todo mês, você acumulará:',
                      style: TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildProjectionBox('Em 3 Meses', simulatedExpenseCents * 3),
                        _buildProjectionBox('Em 6 Meses', simulatedExpenseCents * 6),
                        _buildProjectionBox('Em 1 Ano', simulatedExpenseCents * 12),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProjectionBox(String period, int cents) {
    return Column(
      children: [
        Text(
          period,
          style: const TextStyle(fontSize: 12, color: Colors.white70),
        ),
        const SizedBox(height: 4),
        Text(
          CurrencyFormatter.format(cents),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.sunYellow,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}
