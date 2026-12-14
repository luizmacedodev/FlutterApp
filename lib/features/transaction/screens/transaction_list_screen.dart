import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fluxo_caixa/features/transaction/providers/transaction_provider.dart';
import 'package:fluxo_caixa/features/transaction/screens/transaction_form_screen.dart';
import 'package:fluxo_caixa/shared/widgets/confirm_dialog.dart';
import 'package:fluxo_caixa/shared/widgets/empty_state.dart';
import 'package:fluxo_caixa/shared/widgets/transaction_tile.dart';

class TransactionListScreen extends StatelessWidget {
  const TransactionListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final transactions = provider.allTransactions;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Todas as Movimentações'),
      ),
      body: transactions.isEmpty
          ? const EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Nenhuma movimentação registrada',
              subtitle: 'Toque no botão + para cadastrar sua primeira transação.',
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: transactions.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final transaction = transactions[index];
                return TransactionTile(
                  transaction: transaction,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => TransactionFormScreen(
                          initialTransaction: transaction,
                        ),
                      ),
                    );
                  },
                  onDelete: () async {
                    final confirm = await ConfirmDialog.show(
                      context,
                      title: 'Excluir transação?',
                      content: 'Deseja realmente excluir "${transaction.description}"?',
                      confirmText: 'Excluir',
                      confirmColor: Colors.red,
                    );
                    if (confirm == true) {
                      await provider.deleteTransaction(transaction.id!);
                    }
                  },
                );
              },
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
