import 'package:flutter/material.dart';
import 'package:fluxo_caixa/core/theme/app_colors.dart';
import 'package:fluxo_caixa/core/utils/currency_formatter.dart';
import 'package:fluxo_caixa/core/utils/date_formatter.dart';
import 'package:fluxo_caixa/features/transaction/models/transaction.dart';

class TransactionTile extends StatelessWidget {
  final Transaction transaction;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const TransactionTile({
    super.key,
    required this.transaction,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type.isIncome;
    final color = isIncome ? AppColors.income : AppColors.expense;
    final prefix = isIncome ? '+ ' : '- ';

    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: transaction.category.color.withValues(alpha: 0.15),
        child: Icon(
          transaction.category.icon,
          color: transaction.category.color,
        ),
      ),
      title: Text(
        transaction.description,
        style: const TextStyle(fontWeight: FontWeight.w600),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '${transaction.category.label} • ${DateFormatter.formatDate(transaction.date)}',
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$prefix${CurrencyFormatter.format(transaction.amountCents)}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: color,
            ),
          ),
          if (onDelete != null)
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 20),
              onPressed: onDelete,
            ),
        ],
      ),
    );
  }
}

