import 'package:flutter_test/flutter_test.dart';
import 'package:fluxo_caixa/core/utils/currency_formatter.dart';
import 'package:fluxo_caixa/features/category/models/category.dart';
import 'package:fluxo_caixa/features/transaction/models/transaction.dart';
import 'package:fluxo_caixa/features/transaction/models/transaction_type.dart';
import 'package:fluxo_caixa/features/transaction/services/transaction_service.dart';

void main() {
  group('CurrencyFormatter Tests', () {
    test('converts cents to formatted BRL string', () {
      expect(CurrencyFormatter.format(15000), contains('150,00'));
      expect(CurrencyFormatter.format(0), contains('0,00'));
      expect(CurrencyFormatter.format(99), contains('0,99'));
    });

    test('parses string to cents correctly', () {
      expect(CurrencyFormatter.tryParseToCents('150,50'), 15050);
      expect(CurrencyFormatter.tryParseToCents('150.50'), 15050);
      expect(CurrencyFormatter.tryParseToCents('0,99'), 99);
      expect(CurrencyFormatter.tryParseToCents('invalid'), isNull);
      expect(CurrencyFormatter.tryParseToCents('-10'), isNull);
    });
  });

  group('TransactionService Business Rules Tests', () {
    final t1 = Transaction(
      id: 'tx_1',
      userId: 'user_123',
      description: 'Salário',
      amountCents: 500000, // R$ 5.000,00
      type: TransactionType.income,
      category: TransactionCategory.salary,
      date: DateTime.now(),
      createdAt: DateTime.now(),
    );

    final t2 = Transaction(
      id: 'tx_2',
      userId: 'user_123',
      description: 'Mercado',
      amountCents: 150000, // R$ 1.500,00
      type: TransactionType.expense,
      category: TransactionCategory.food,
      date: DateTime.now(),
      createdAt: DateTime.now(),
    );

    test('calculates correct balance, income and expense', () {
      final list = [t1, t2];
      expect(TransactionService.calculateTotalIncome(list), 500000);
      expect(TransactionService.calculateTotalExpenses(list), 150000);
      expect(TransactionService.calculateBalance(list), 350000);
    });

    test('validates valid transaction without throwing', () {
      expect(
        () => TransactionService.validate(
          description: 'Aluguel',
          amountCents: 100000,
          type: TransactionType.expense,
          category: TransactionCategory.housing,
        ),
        returnsNormally,
      );
    });

    test('throws ArgumentError on empty description', () {
      expect(
        () => TransactionService.validate(
          description: '',
          amountCents: 1000,
          type: TransactionType.expense,
          category: TransactionCategory.food,
        ),
        throwsArgumentError,
      );
    });

    test('throws ArgumentError on zero or negative amount', () {
      expect(
        () => TransactionService.validate(
          description: 'Teste',
          amountCents: 0,
          type: TransactionType.expense,
          category: TransactionCategory.food,
        ),
        throwsArgumentError,
      );
    });

    test('throws ArgumentError on category/type mismatch', () {
      expect(
        () => TransactionService.validate(
          description: 'Salário como despesa',
          amountCents: 10000,
          type: TransactionType.expense,
          category: TransactionCategory.salary,
        ),
        throwsArgumentError,
      );
    });
  });
}
