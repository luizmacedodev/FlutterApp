import 'package:fluxo_caixa/features/category/models/category.dart';
import 'package:fluxo_caixa/features/transaction/models/transaction.dart';
import 'package:fluxo_caixa/features/transaction/models/transaction_type.dart';
import 'package:fluxo_caixa/features/transaction/repositories/transaction_repository.dart';

class TransactionService {
  final TransactionRepository _repository;

  TransactionService({TransactionRepository? repository})
      : _repository = repository ?? TransactionRepository();

  /// Creates a new transaction for the current user.
  Future<Transaction> create({
    required String userId,
    required String description,
    required int amountCents,
    required TransactionType type,
    required TransactionCategory category,
    required DateTime date,
  }) async {
    validate(
      description: description,
      amountCents: amountCents,
      type: type,
      category: category,
    );

    final transaction = Transaction(
      userId: userId,
      description: description.trim(),
      amountCents: amountCents,
      type: type,
      category: category,
      date: date,
      createdAt: DateTime.now(),
    );

    final id = await _repository.insert(transaction);
    return transaction.copyWith(id: id);
  }

  /// Updates an existing transaction.
  Future<Transaction> update({
    required String id,
    required String userId,
    required String description,
    required int amountCents,
    required TransactionType type,
    required TransactionCategory category,
    required DateTime date,
  }) async {
    validate(
      description: description,
      amountCents: amountCents,
      type: type,
      category: category,
    );

    final existing = await _repository.getById(id);
    if (existing == null) {
      throw StateError('Transação não encontrada (id: $id).');
    }

    final updated = existing.copyWith(
      userId: userId,
      description: description.trim(),
      amountCents: amountCents,
      type: type,
      category: category,
      date: date,
      updatedAt: DateTime.now(),
    );

    await _repository.update(updated);
    return updated;
  }

  /// Deletes a transaction by id.
  Future<void> delete(String id) async {
    final existing = await _repository.getById(id);
    if (existing == null) {
      throw StateError('Transação não encontrada (id: $id).');
    }
    await _repository.delete(id);
  }

  Future<List<Transaction>> getAll() => _repository.getAll();

  Future<List<Transaction>> getRecent(int limit) =>
      _repository.getRecent(limit);

  Future<List<Transaction>> getByDateRange(
    DateTime start,
    DateTime end, {
    TransactionType? type,
    String? category,
  }) =>
      _repository.getByDateRange(start, end, type: type, category: category);

  /// Validates transaction data. Throws [ArgumentError] on invalid input.
  static void validate({
    required String description,
    required int amountCents,
    required TransactionType type,
    required TransactionCategory category,
  }) {
    if (description.trim().isEmpty) {
      throw ArgumentError('A descrição não pode ser vazia.');
    }
    if (amountCents <= 0) {
      throw ArgumentError('O valor deve ser maior que zero.');
    }
    if (category.type != type) {
      throw ArgumentError(
        'A categoria "${category.label}" não é válida para '
        'o tipo "${type.label}".',
      );
    }
  }

  /// Calculates the total balance from a list of transactions.
  static int calculateBalance(List<Transaction> transactions) {
    int balance = 0;
    for (final t in transactions) {
      if (t.type.isIncome) {
        balance += t.amountCents;
      } else {
        balance -= t.amountCents;
      }
    }
    return balance;
  }

  /// Calculates total income from a list of transactions.
  static int calculateTotalIncome(List<Transaction> transactions) {
    return transactions
        .where((t) => t.type.isIncome)
        .fold(0, (sum, t) => sum + t.amountCents);
  }

  /// Calculates total expenses from a list of transactions.
  static int calculateTotalExpenses(List<Transaction> transactions) {
    return transactions
        .where((t) => t.type.isExpense)
        .fold(0, (sum, t) => sum + t.amountCents);
  }
}
