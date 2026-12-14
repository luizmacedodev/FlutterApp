import 'package:flutter/material.dart';
import 'package:fluxo_caixa/core/theme/app_colors.dart';
import 'package:fluxo_caixa/core/utils/currency_formatter.dart';

class SummaryCard extends StatelessWidget {
  final int incomeCents;
  final int expenseCents;

  const SummaryCard({
    super.key,
    required this.incomeCents,
    required this.expenseCents,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Receitas Card (Turquesa Tropical)
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.nightCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.tropicalTeal.withValues(alpha: 0.4),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.tropicalTeal.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.arrow_upward, color: AppColors.tropicalTeal, size: 18),
                    SizedBox(width: 6),
                    Text(
                      'Receitas',
                      style: TextStyle(
                        color: AppColors.tropicalTeal,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  CurrencyFormatter.format(incomeCents),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Despesas Card (Rosa Neon)
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.nightCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.neonPink.withValues(alpha: 0.4),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.neonPink.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.arrow_downward, color: AppColors.neonPink, size: 18),
                    SizedBox(width: 6),
                    Text(
                      'Despesas',
                      style: TextStyle(
                        color: AppColors.neonPink,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  CurrencyFormatter.format(expenseCents),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
