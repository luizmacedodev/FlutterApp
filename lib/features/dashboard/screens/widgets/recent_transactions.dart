import 'package:flutter/material.dart';
import 'package:fluxo_caixa/features/transaction/models/transaction.dart';
import 'package:fluxo_caixa/features/transaction/screens/transaction_form_screen.dart';
import 'package:fluxo_caixa/shared/widgets/empty_state.dart';
import 'package:fluxo_caixa/shared/widgets/transaction_tile.dart';

class RecentTransactions extends StatelessWidget {
  final List<Transaction> transactions;
  final VoidCallback onSeeAll;

  const RecentTransactions({
    super.key,
    required this.transactions,
    required this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Transações Recentes',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            if (transactions.isNotEmpty)
              TextButton(
                onPressed: onSeeAll,
                child: const Text('Ver todas'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (transactions.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: EmptyState(
                icon: Icons.receipt_long_outlined,
                title: 'Nenhuma movimentação ainda',
                subtitle: 'Toque em "+" para adicionar sua primeira transação.',
              ),
            ),
          )
        else
          Card(
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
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
                );
              },
            ),
          ),
      ],
    );
  }
}
