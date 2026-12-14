import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fluxo_caixa/core/theme/app_colors.dart';
import 'package:fluxo_caixa/core/utils/currency_formatter.dart';
import 'package:fluxo_caixa/core/utils/date_formatter.dart';
import 'package:fluxo_caixa/features/bills/models/bill.dart';
import 'package:fluxo_caixa/features/bills/providers/bill_provider.dart';
import 'package:fluxo_caixa/features/bills/screens/bill_form_screen.dart';
import 'package:fluxo_caixa/features/transaction/providers/transaction_provider.dart';
import 'package:fluxo_caixa/shared/widgets/confirm_dialog.dart';
import 'package:fluxo_caixa/shared/widgets/empty_state.dart';

class BillsScreen extends StatefulWidget {
  const BillsScreen({super.key});

  @override
  State<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends State<BillsScreen> {
  int _selectedFilter = 0; // 0 = Todas, 1 = Pendentes, 2 = Pagas

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BillProvider>().loadBills();
    });
  }

  @override
  Widget build(BuildContext context) {
    final billProvider = context.watch<BillProvider>();
    final transactionProvider = context.read<TransactionProvider>();
    final bills = billProvider.bills;

    final filtered = bills.where((b) {
      if (_selectedFilter == 1) return !b.isPaid;
      if (_selectedFilter == 2) return b.isPaid;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contas a Pagar'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => billProvider.loadBills(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Banner Resumo Vice City
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              decoration: BoxDecoration(
                gradient: AppColors.viceCityGradient,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.neonPink.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      const Text(
                        'Total Pendente',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        CurrencyFormatter.format(billProvider.totalPendingCents),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Container(width: 1, height: 35, color: Colors.white24),
                  Column(
                    children: [
                      const Text(
                        'Contas Vencidas',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${billProvider.overdueCount}',
                        style: TextStyle(
                          color: billProvider.overdueCount > 0
                              ? AppColors.sunYellow
                              : Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Filtros
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Todas'),
                  selected: _selectedFilter == 0,
                  onSelected: (_) => setState(() => _selectedFilter = 0),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Pendentes'),
                  selected: _selectedFilter == 1,
                  onSelected: (_) => setState(() => _selectedFilter = 1),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Pagas'),
                  selected: _selectedFilter == 2,
                  onSelected: (_) => setState(() => _selectedFilter = 2),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          Expanded(
            child: billProvider.isLoading && bills.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? const EmptyState(
                        icon: Icons.check_circle_outline,
                        title: 'Nenhuma conta encontrada',
                        subtitle: 'Toque no botão + para adicionar uma conta a pagar.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final bill = filtered[index];
                          final isOverdue = bill.isOverdue;
                          final isToday = bill.isDueToday;

                          Color statusColor = AppColors.tropicalTeal;
                          String statusText = 'Em dia';

                          if (bill.isPaid) {
                            statusColor = Colors.green;
                            statusText = 'Paga';
                          } else if (isOverdue) {
                            statusColor = AppColors.neonPink;
                            statusText = 'Vencida!';
                          } else if (isToday) {
                            statusColor = AppColors.sunYellow;
                            statusText = 'Vence Hoje!';
                          }

                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: statusColor.withValues(alpha: 0.15),
                                child: Icon(
                                  bill.isPaid
                                      ? Icons.check
                                      : (isOverdue ? Icons.warning_amber : bill.category.icon),
                                  color: statusColor,
                                ),
                              ),
                              title: Text(
                                bill.title,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  decoration: bill.isPaid
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Vencimento: ${DateFormatter.formatDate(bill.dueDate)}',
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: statusColor.withValues(alpha: 0.2),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          statusText,
                                          style: TextStyle(
                                            color: statusColor,
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      if (bill.notificationType != BillNotificationType.none) ...[
                                        const SizedBox(width: 6),
                                        const Icon(
                                          Icons.notifications_active_outlined,
                                          size: 14,
                                          color: AppColors.tropicalTeal,
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    CurrencyFormatter.format(bill.amountCents),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: bill.isPaid ? Colors.grey : AppColors.neonPink,
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      bill.isPaid
                                          ? Icons.check_circle
                                          : Icons.radio_button_unchecked,
                                      color: bill.isPaid ? Colors.green : AppColors.neonPink,
                                    ),
                                    tooltip: bill.isPaid
                                        ? 'Marcar como não paga'
                                        : 'Marcar como paga',
                                    onPressed: () {
                                      billProvider.togglePaid(
                                        bill,
                                        transactionProvider: transactionProvider,
                                      );
                                    },
                                  ),
                                ],
                              ),
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => BillFormScreen(initialBill: bill),
                                  ),
                                );
                              },
                              onLongPress: () async {
                                final confirm = await ConfirmDialog.show(
                                  context,
                                  title: 'Excluir conta?',
                                  content: 'Deseja remover "${bill.title}"?',
                                  confirmText: 'Excluir',
                                  confirmColor: Colors.red,
                                );
                                if (confirm == true) {
                                  await billProvider.deleteBill(bill.id!);
                                }
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const BillFormScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

