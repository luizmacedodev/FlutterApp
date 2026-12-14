import 'package:flutter/material.dart';
import 'package:fluxo_caixa/features/category/models/category.dart';
import 'package:fluxo_caixa/features/transaction/models/transaction_type.dart';

class FilterBar extends StatelessWidget {
  final TransactionType? selectedType;
  final TransactionCategory? selectedCategory;
  final ValueChanged<TransactionType?> onTypeChanged;
  final ValueChanged<TransactionCategory?> onCategoryChanged;
  final VoidCallback onClearFilters;

  const FilterBar({
    super.key,
    required this.selectedType,
    required this.selectedCategory,
    required this.onTypeChanged,
    required this.onCategoryChanged,
    required this.onClearFilters,
  });

  @override
  Widget build(BuildContext context) {
    final hasActiveFilter = selectedType != null || selectedCategory != null;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          FilterChip(
            label: const Text('Todas'),
            selected: selectedType == null,
            onSelected: (_) => onTypeChanged(null),
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: const Text('Receitas'),
            selected: selectedType == TransactionType.income,
            onSelected: (_) => onTypeChanged(
              selectedType == TransactionType.income ? null : TransactionType.income,
            ),
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: const Text('Despesas'),
            selected: selectedType == TransactionType.expense,
            onSelected: (_) => onTypeChanged(
              selectedType == TransactionType.expense ? null : TransactionType.expense,
            ),
          ),
          const SizedBox(width: 8),
          PopupMenuButton<TransactionCategory?>(
            initialValue: selectedCategory,
            tooltip: 'Filtrar por Categoria',
            child: Chip(
              avatar: const Icon(Icons.filter_list, size: 16),
              label: Text(
                selectedCategory != null
                    ? selectedCategory!.label
                    : 'Categoria',
              ),
            ),
            onSelected: (cat) => onCategoryChanged(cat),
            itemBuilder: (context) {
              final categories = selectedType != null
                  ? TransactionCategory.forType(selectedType!)
                  : TransactionCategory.values;

              return [
                const PopupMenuItem<TransactionCategory?>(
                  value: null,
                  child: Text('Todas as categorias'),
                ),
                ...categories.map(
                  (c) => PopupMenuItem<TransactionCategory?>(
                    value: c,
                    child: Row(
                      children: [
                        Icon(c.icon, color: c.color, size: 18),
                        const SizedBox(width: 8),
                        Text(c.label),
                      ],
                    ),
                  ),
                ),
              ];
            },
          ),
          if (hasActiveFilter) ...[
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.close, size: 20),
              tooltip: 'Limpar filtros',
              onPressed: onClearFilters,
            ),
          ],
        ],
      ),
    );
  }
}

