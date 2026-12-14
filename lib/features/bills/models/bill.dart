import 'package:fluxo_caixa/features/category/models/category.dart';

enum BillNotificationType {
  onDay(label: 'No dia do vencimento'),
  oneDayBefore(label: '1 dia antes'),
  both(label: 'No dia e 1 dia antes'),
  none(label: 'Não notificar');

  final String label;
  const BillNotificationType({required this.label});
}

class Bill {
  final String? id;
  final String userId;
  final String title;
  final int amountCents;
  final DateTime dueDate;
  final TransactionCategory category;
  final bool isPaid;
  final BillNotificationType notificationType;
  final DateTime createdAt;
  final DateTime? paidAt;

  const Bill({
    this.id,
    required this.userId,
    required this.title,
    required this.amountCents,
    required this.dueDate,
    required this.category,
    this.isPaid = false,
    this.notificationType = BillNotificationType.both,
    required this.createdAt,
    this.paidAt,
  });

  bool get isOverdue {
    if (isPaid) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return due.isBefore(today);
  }

  bool get isDueToday {
    if (isPaid) return false;
    final now = DateTime.now();
    return dueDate.year == now.year &&
        dueDate.month == now.month &&
        dueDate.day == now.day;
  }

  Bill copyWith({
    String? id,
    String? userId,
    String? title,
    int? amountCents,
    DateTime? dueDate,
    TransactionCategory? category,
    bool? isPaid,
    BillNotificationType? notificationType,
    DateTime? createdAt,
    DateTime? paidAt,
  }) {
    return Bill(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      amountCents: amountCents ?? this.amountCents,
      dueDate: dueDate ?? this.dueDate,
      category: category ?? this.category,
      isPaid: isPaid ?? this.isPaid,
      notificationType: notificationType ?? this.notificationType,
      createdAt: createdAt ?? this.createdAt,
      paidAt: paidAt ?? this.paidAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'title': title,
      'amount_cents': amountCents,
      'due_date': dueDate.toIso8601String(),
      'category': category.name,
      'is_paid': isPaid,
      'notification_type': notificationType.name,
      'created_at': createdAt.toIso8601String(),
      'paid_at': paidAt?.toIso8601String(),
    };
  }

  factory Bill.fromMap(Map<String, dynamic> map, [String? docId]) {
    return Bill(
      id: docId ?? (map['id'] as String?),
      userId: map['user_id'] as String? ?? '',
      title: map['title'] as String,
      amountCents: map['amount_cents'] as int,
      dueDate: DateTime.parse(map['due_date'] as String),
      category: TransactionCategory.values.byName(map['category'] as String),
      isPaid: map['is_paid'] as bool? ?? false,
      notificationType: BillNotificationType.values.byName(
        map['notification_type'] as String? ?? BillNotificationType.both.name,
      ),
      createdAt: DateTime.parse(map['created_at'] as String),
      paidAt: map['paid_at'] != null
          ? DateTime.parse(map['paid_at'] as String)
          : null,
    );
  }
}

