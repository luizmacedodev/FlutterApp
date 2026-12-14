import 'package:flutter/foundation.dart';
import 'package:fluxo_caixa/features/bills/models/bill.dart';
import 'package:fluxo_caixa/features/bills/repositories/bill_repository.dart';
import 'package:fluxo_caixa/features/bills/services/bill_service.dart';
import 'package:fluxo_caixa/features/transaction/models/transaction_type.dart';
import 'package:fluxo_caixa/features/transaction/providers/transaction_provider.dart';

class BillProvider extends ChangeNotifier {
  String? _userId;
  BillRepository _repository;
  BillService _service;

  BillProvider({String? userId})
      : _userId = userId,
        _repository = BillRepository(userId: userId),
        _service = BillService(repository: BillRepository(userId: userId));

  List<Bill> _bills = [];
  List<Bill> get bills => _bills;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  void updateUserId(String? newUserId) {
    if (_userId == newUserId) return;
    _userId = newUserId;
    _repository = BillRepository(userId: _userId);
    _service = BillService(repository: _repository);

    if (_userId != null && _userId!.isNotEmpty) {
      loadBills();
    } else {
      _bills = [];
      notifyListeners();
    }
  }

  Future<void> loadBills() async {
    if (_userId == null || _userId!.isEmpty) return;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _bills = await _service.getAll();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addBill(Bill bill) async {
    await _service.create(bill);
    await loadBills();
  }

  Future<void> updateBill(Bill bill) async {
    await _service.update(bill);
    await loadBills();
  }

  Future<void> deleteBill(String id) async {
    await _service.delete(id);
    await loadBills();
  }

  /// Marca a conta como paga e, opcionalmente, registra uma despesa no TransactionProvider
  Future<void> togglePaid(Bill bill, {TransactionProvider? transactionProvider}) async {
    final newIsPaid = !bill.isPaid;
    final updated = bill.copyWith(
      isPaid: newIsPaid,
      paidAt: newIsPaid ? DateTime.now() : null,
    );

    await updateBill(updated);

    if (newIsPaid && transactionProvider != null) {
      // Cria a despesa correspondente nas transações
      await transactionProvider.addTransaction(
        description: 'Pagamento: ${bill.title}',
        amountCents: bill.amountCents,
        type: TransactionType.expense,
        category: bill.category,
        date: DateTime.now(),
      );
    }
  }

  int get totalPendingCents => _bills
      .where((b) => !b.isPaid)
      .fold(0, (sum, b) => sum + b.amountCents);

  int get totalPaidCents => _bills
      .where((b) => b.isPaid)
      .fold(0, (sum, b) => sum + b.amountCents);

  int get overdueCount => _bills.where((b) => b.isOverdue).length;
}

