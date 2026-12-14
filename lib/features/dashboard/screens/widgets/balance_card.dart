import 'package:flutter/material.dart';
import 'package:fluxo_caixa/core/theme/app_colors.dart';
import 'package:fluxo_caixa/core/utils/currency_formatter.dart';

class BalanceCard extends StatelessWidget {
  final int totalBalanceCents;

  const BalanceCard({super.key, required this.totalBalanceCents});

  @override
  Widget build(BuildContext context) {
    final isNegative = totalBalanceCents < 0;

    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.viceCityGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.neonPink.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(22.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.account_balance_wallet,
                      size: 22,
                      color: Colors.white,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Saldo Total Disponível',
                      style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'VICE CITY',
                    style: TextStyle(
                      color: AppColors.tropicalTeal,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              CurrencyFormatter.format(totalBalanceCents),
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
                color: isNegative ? AppColors.sunYellow : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
