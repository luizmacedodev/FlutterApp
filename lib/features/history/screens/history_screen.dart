import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fluxo_caixa/core/utils/date_formatter.dart';
import 'package:fluxo_caixa/features/category/models/category.dart';
import 'package:fluxo_caixa/features/history/screens/widgets/filter_bar.dart';
import 'package:fluxo_caixa/features/transaction/models/transaction.dart';
import 'package:fluxo_caixa/features/transaction/models/transaction_type.dart';
import 'package:fluxo_caixa/features/transaction/providers/transaction_provider.dart';
import 'package:fluxo_caixa/features/transaction/screens/transaction_form_screen.dart';
import 'package:fluxo_caixa/shared/widgets/confirm_dialog.dart';
import 'package:fluxo_caixa/shared/widgets/empty_state.dart';
import 'package:fluxo_caixa/shared/widgets/transaction_tile.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  TransactionType? _selectedType;
  TransactionCategory? _selectedCategory;
  DateTimeRange? _selectedDateRange;

  void _clearFilters() {
    setState(() {
      _selectedType = null;
      _selectedCategory = null;
      _selectedDateRange = null;
    });
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      initialDateRange: _selectedDateRange,
    );
    if (picked != null) {
      setState(() => _selectedDateRange = picked);
    }
  }

  List<Transaction> _filter(List<Transaction> transactions) {
    return transactions.where((t) {
      if (_selectedType != null && t.type != _selectedType) return false;
      if (_selectedCategory != null && t.category != _selectedCategory) {
        return false;
      }
      if (_selectedDateRange != null) {
        final start = DateTime(
          _selectedDateRange!.start.year,
          _selectedDateRange!.start.month,
          _selectedDateRange!.start.day,
        );
        final end = DateTime(
          _selectedDateRange!.end.year,
          _selectedDateRange!.end.month,
          _selectedDateRange!.end.day,
          23,
          59,
          59,
        );
        if (t.date.isBefore(start) || t.date.isAfter(end)) return false;
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final filtered = _filter(provider.allTransactions);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Histórico de Movimentações'),
        actions: [
          IconButton(
            icon: Icon(
              Icons.date_range,
              color: _selectedDateRange != null
                  ? Theme.of(context).colorScheme.primary
                  : null,
            ),
            tooltip: 'Filtrar por período',
            onPressed: _pickDateRange,
          ),
          if (_selectedDateRange != null)
            IconButton(
              icon: const Icon(Icons.date_range_outlined),
              tooltip: 'Remover filtro de data',
              onPressed: () => setState(() => _selectedDateRange = null),
            ),
        ],
      ),
      body: Column(
        children: [
          FilterBar(
            selectedType: _selectedType,
            selectedCategory: _selectedCategory,
            onTypeChanged: (type) => setState(() {
              _selectedType = type;
              if (_selectedCategory != null &&
                  _selectedType != null &&
                  _selectedCategory!.type != _selectedType) {
                _selectedCategory = null;
              }
            }),
            onCategoryChanged: (cat) => setState(() => _selectedCategory = cat),
            onClearFilters: _clearFilters,
          ),
          if (_selectedDateRange != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  Chip(
                    avatar: const Icon(Icons.calendar_today, size: 14),
                    label: Text(
                      '${DateFormatter.formatDate(_selectedDateRange!.start)} até ${DateFormatter.formatDate(_selectedDateRange!.end)}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    onDeleted: () => setState(() => _selectedDateRange = null),
                  ),
                ],
              ),
            ),
          Expanded(
            child: filtered.isEmpty
                ? const EmptyState(
                    icon: Icons.search_off,
                    title: 'Nenhuma transação encontrada',
                    subtitle: 'Tente alterar os filtros selecionados.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      return TransactionTile(
                        transaction: item,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => TransactionFormScreen(
                                initialTransaction: item,
                              ),
                            ),
                          );
                        },
                        onDelete: () async {
                          final confirm = await ConfirmDialog.show(
                            context,
                            title: 'Excluir movimentação?',
                            content: 'Deseja remover "${item.description}"?',
                            confirmText: 'Excluir',
                            confirmColor: Colors.red,
                          );
                          if (confirm == true) {
                            await provider.deleteTransaction(item.id!);
                          }
                        },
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
              builder: (_) => const TransactionFormScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
