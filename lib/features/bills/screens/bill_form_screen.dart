import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fluxo_caixa/core/theme/app_colors.dart';
import 'package:fluxo_caixa/core/utils/currency_formatter.dart';
import 'package:fluxo_caixa/core/utils/date_formatter.dart';
import 'package:fluxo_caixa/features/auth/providers/auth_provider.dart';
import 'package:fluxo_caixa/features/bills/models/bill.dart';
import 'package:fluxo_caixa/features/bills/providers/bill_provider.dart';
import 'package:fluxo_caixa/features/category/models/category.dart';
import 'package:fluxo_caixa/features/transaction/models/transaction_type.dart';

class BillFormScreen extends StatefulWidget {
  final Bill? initialBill;

  const BillFormScreen({super.key, this.initialBill});

  @override
  State<BillFormScreen> createState() => _BillFormScreenState();
}

class _BillFormScreenState extends State<BillFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _amountController;
  late DateTime _dueDate;
  late TransactionCategory _category;
  late BillNotificationType _notificationType;

  bool get isEditing => widget.initialBill != null;

  @override
  void initState() {
    super.initState();
    final b = widget.initialBill;
    if (b != null) {
      _titleController = TextEditingController(text: b.title);
      _amountController = TextEditingController(
        text: CurrencyFormatter.formatWithoutSymbol(b.amountCents),
      );
      _dueDate = b.dueDate;
      _category = b.category;
      _notificationType = b.notificationType;
    } else {
      _titleController = TextEditingController();
      _amountController = TextEditingController();
      _dueDate = DateTime.now().add(const Duration(days: 3));
      _category = TransactionCategory.bills;
      _notificationType = BillNotificationType.both;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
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

    final userId = context.read<AuthProvider>().user?.uid;
    if (userId == null) return;

    final billProvider = context.read<BillProvider>();

    try {
      if (isEditing) {
        final updated = widget.initialBill!.copyWith(
          title: _titleController.text.trim(),
          amountCents: amountCents,
          dueDate: _dueDate,
          category: _category,
          notificationType: _notificationType,
        );
        await billProvider.updateBill(updated);
      } else {
        final newBill = Bill(
          userId: userId,
          title: _titleController.text.trim(),
          amountCents: amountCents,
          dueDate: _dueDate,
          category: _category,
          notificationType: _notificationType,
          createdAt: DateTime.now(),
        );
        await billProvider.addBill(newBill);
      }

      if (mounted) Navigator.of(context).pop();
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
    final categories = TransactionCategory.forType(TransactionType.expense);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Conta' : 'Nova Conta a Pagar'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Descrição da Conta',
                  hintText: 'Ex: Fatura Cartão, Aluguel, Internet',
                  prefixIcon: Icon(Icons.receipt_long, color: AppColors.neonPink),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Informe a descrição da conta';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Valor a Pagar (R\$)',
                  hintText: '0,00',
                  prefixIcon: Icon(Icons.attach_money, color: AppColors.tropicalTeal),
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
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Categoria',
                  prefixIcon: Icon(Icons.category_outlined, color: AppColors.electricPurple),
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
                  if (cat != null) setState(() => _category = cat);
                },
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                tileColor: AppColors.nightCard,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: AppColors.electricPurple.withValues(alpha: 0.3)),
                ),
                leading: const Icon(Icons.event, color: AppColors.neonPink),
                title: const Text('Data de Vencimento'),
                subtitle: Text(
                  DateFormatter.formatDate(_dueDate),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                trailing: TextButton(
                  onPressed: _pickDate,
                  child: const Text('Escolher'),
                ),
                onTap: _pickDate,
              ),
              const SizedBox(height: 20),
              const Text(
                'Lembretes e Notificações:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: AppColors.tropicalTeal,
                ),
              ),
              const SizedBox(height: 8),
              ...BillNotificationType.values.map(
                (type) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    _notificationType == type
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: _notificationType == type
                        ? AppColors.neonPink
                        : Colors.white54,
                  ),
                  title: Text(type.label),
                  onTap: () {
                    setState(() => _notificationType = type);
                  },
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check),
                label: Text(isEditing ? 'Atualizar Conta' : 'Salvar Conta'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.neonPink,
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
