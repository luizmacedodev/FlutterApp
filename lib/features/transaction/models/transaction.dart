import 'package:fluxo_caixa/features/category/models/category.dart';
import 'package:fluxo_caixa/features/transaction/models/transaction_type.dart';

class Transaction {
  final String? id;
  final String userId;
  final String description;
  final int amountCents;
  final TransactionType type;
  final TransactionCategory category;
  final DateTime date;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Transaction({
    this.id,
    required this.userId,
    required this.description,
    required this.amountCents,
    required this.type,
    required this.category,
    required this.date,
    required this.createdAt,
    this.updatedAt,
  });

  Transaction copyWith({
    String? id,
    String? userId,
    String? description,
    int? amountCents,
    TransactionType? type,
    TransactionCategory? category,
    DateTime? date,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Transaction(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      description: description ?? this.description,
      amountCents: amountCents ?? this.amountCents,
      type: type ?? this.type,
      category: category ?? this.category,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'description': description,
      'amount_cents': amountCents,
      'type': type.name,
      'category': category.name,
      'date': date.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map, [String? docId]) {
    return Transaction(
      id: docId ?? (map['id'] as String?),
      userId: map['user_id'] as String? ?? '',
      description: map['description'] as String,
      amountCents: map['amount_cents'] as int,
      type: TransactionType.values.byName(map['type'] as String),
      category: TransactionCategory.values.byName(map['category'] as String),
      date: DateTime.parse(map['date'] as String),
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Transaction &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'Transaction(id: $id, userId: $userId, description: $description, '
      'amountCents: $amountCents, type: $type, category: $category)';
}
