import 'package:flutter/material.dart';
import 'package:fluxo_caixa/features/transaction/models/transaction_type.dart';

enum TransactionCategory {
  // Receitas
  salary(
    label: 'Salário',
    icon: Icons.work_outline,
    color: Color(0xFF1565C0),
    type: TransactionType.income,
  ),
  freelance(
    label: 'Freelance',
    icon: Icons.laptop_mac,
    color: Color(0xFF00838F),
    type: TransactionType.income,
  ),
  investments(
    label: 'Investimentos',
    icon: Icons.trending_up,
    color: Color(0xFF2E7D32),
    type: TransactionType.income,
  ),
  gift(
    label: 'Presente',
    icon: Icons.card_giftcard,
    color: Color(0xFFAD1457),
    type: TransactionType.income,
  ),
  otherIncome(
    label: 'Outros',
    icon: Icons.attach_money,
    color: Color(0xFF546E7A),
    type: TransactionType.income,
  ),

  // Despesas
  food(
    label: 'Alimentação',
    icon: Icons.restaurant,
    color: Color(0xFFEF6C00),
    type: TransactionType.expense,
  ),
  transport(
    label: 'Transporte',
    icon: Icons.directions_car,
    color: Color(0xFF283593),
    type: TransactionType.expense,
  ),
  housing(
    label: 'Moradia',
    icon: Icons.home_outlined,
    color: Color(0xFF4E342E),
    type: TransactionType.expense,
  ),
  health(
    label: 'Saúde',
    icon: Icons.local_hospital,
    color: Color(0xFFC62828),
    type: TransactionType.expense,
  ),
  education(
    label: 'Educação',
    icon: Icons.school,
    color: Color(0xFF6A1B9A),
    type: TransactionType.expense,
  ),
  leisure(
    label: 'Lazer',
    icon: Icons.sports_esports,
    color: Color(0xFFF9A825),
    type: TransactionType.expense,
  ),
  clothing(
    label: 'Vestuário',
    icon: Icons.checkroom,
    color: Color(0xFF00897B),
    type: TransactionType.expense,
  ),
  bills(
    label: 'Contas',
    icon: Icons.receipt_long,
    color: Color(0xFFD84315),
    type: TransactionType.expense,
  ),
  otherExpense(
    label: 'Outros',
    icon: Icons.money_off,
    color: Color(0xFF78909C),
    type: TransactionType.expense,
  );

  const TransactionCategory({
    required this.label,
    required this.icon,
    required this.color,
    required this.type,
  });

  final String label;
  final IconData icon;
  final Color color;
  final TransactionType type;

  /// Returns categories available for the given type.
  static List<TransactionCategory> forType(TransactionType type) {
    return values.where((c) => c.type == type).toList();
  }
}

