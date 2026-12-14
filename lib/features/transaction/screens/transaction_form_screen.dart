import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fluxo_caixa/core/utils/currency_formatter.dart';
import 'package:fluxo_caixa/core/utils/date_formatter.dart';
import 'package:fluxo_caixa/features/category/models/category.dart';
import 'package:fluxo_caixa/features/transaction/models/transaction.dart';
import 'package:fluxo_caixa/features/transaction/models/transaction_type.dart';
import 'package:fluxo_caixa/features/transaction/providers/transaction_provider.dart';

class TransactionFormScreen extends StatefulWidget {
  final Transaction? initialTransaction;

  const TransactionFormScreen({super.key, this.initialTransaction});

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _descriptionController;
  late TextEditingController _amountController;
  late TransactionType _selectedType;
  late TransactionCategory _selectedCategory;
  late DateTime _selectedDate;

  bool get isEditing => widget.initialTransaction != null;

  @override
  void initState() {
    super.initState();
    final t = widget.initialTransaction;
    if (t != null) {
      _descriptionController = TextEditingController(text: t.description);
      _amountController = TextEditingController(
        text: CurrencyFormatter.formatWithoutSymbol(t.amountCents),
      );
      _selectedType = t.type;
      _selectedCategory = t.category;
      _selectedDate = t.date;
    } else {
      _descriptionController = TextEditingController();
      _amountController = TextEditingController();
      _selectedType = TransactionType.expense;
      _selectedCategory = TransactionCategory.food;
      _selectedDate = DateTime.now();
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final amountCents = CurrencyFormatter.tryParseToCents(_amountController.text);
    if (amountCents == null || amountCents <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe um valor válido maior que zero.')),
      );
      return;
    }

    final provider = context.read<TransactionProvider>();
    try {
      if (isEditing) {
        await provider.updateTransaction(
          id: widget.initialTransaction!.id!,
          description: _descriptionController.text,
          amountCents: amountCents,
          type: _selectedType,
          category: _selectedCategory,
          date: _selectedDate,
        );
      } else {
        await provider.addTransaction(
          description: _descriptionController.text,
          amountCents: amountCents,
          type: _selectedType,
          category: _selectedCategory,
          date: _selectedDate,
        );
      }
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao salvar: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = TransactionCategory.forType(_selectedType);
    if (!categories.contains(_selectedCategory)) {
      _selectedCategory = categories.first;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Transação' : 'Nova Transação'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<TransactionType>(
                segments: const [
                  ButtonSegment(
                    value: TransactionType.expense,
                    label: Text('Despesa'),
                    icon: Icon(Icons.arrow_downward, color: Colors.red),
                  ),
                  ButtonSegment(
                    value: TransactionType.income,
                    label: Text('Receita'),
                    icon: Icon(Icons.arrow_upward, color: Colors.green),
                  ),
                ],
                selected: {_selectedType},
                onSelectionChanged: (set) {
                  setState(() {
                    _selectedType = set.first;
                    _selectedCategory = TransactionCategory.forType(_selectedType).first;
                  });
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Descrição',
                  hintText: 'Ex: Compras de mercado',
                  prefixIcon: Icon(Icons.edit_note),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Informe uma descrição';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Valor (R\$)',
                  hintText: '0,00',
                  prefixIcon: Icon(Icons.attach_money),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Informe o valor';
                  }
                  final cents = CurrencyFormatter.tryParseToCents(val);
                  if (cents == null || cents <= 0) {
                    return 'Valor inválido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<TransactionCategory>(
                initialValue: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Categoria',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: categories.map((cat) {
                  return DropdownMenuItem(
                    value: cat,
                    child: Row(
                      children: [
                        Icon(cat.icon, color: cat.color, size: 20),
                        const SizedBox(width: 8),
                        Text(cat.label),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (cat) {
                  if (cat != null) {
                    setState(() => _selectedCategory = cat);
                  }
                },
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today),
                title: const Text('Data da movimentação'),
                subtitle: Text(DateFormatter.formatDate(_selectedDate)),
                trailing: TextButton(
                  onPressed: _pickDate,
                  child: const Text('Alterar'),
                ),
                onTap: _pickDate,
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check),
                label: Text(isEditing ? 'Atualizar' : 'Salvar Transação'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
