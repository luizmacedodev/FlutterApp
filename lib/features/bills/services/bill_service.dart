import 'package:fluxo_caixa/core/services/notification_service.dart';
import 'package:fluxo_caixa/core/utils/currency_formatter.dart';
import 'package:fluxo_caixa/features/bills/models/bill.dart';
import 'package:fluxo_caixa/features/bills/repositories/bill_repository.dart';

class BillService {
  final BillRepository _repository;
  final NotificationService _notificationService;

  BillService({
    BillRepository? repository,
    NotificationService? notificationService,
  })  : _repository = repository ?? BillRepository(),
        _notificationService = notificationService ?? NotificationService.instance;

  Future<Bill> create(Bill bill) async {
    final id = await _repository.insert(bill);
    final savedBill = bill.copyWith(id: id);
    await _scheduleNotificationsForBill(savedBill);
    return savedBill;
  }

  Future<Bill> update(Bill bill) async {
    await _repository.update(bill);
    await _cancelNotificationsForBill(bill.id!);
    if (!bill.isPaid) {
      await _scheduleNotificationsForBill(bill);
    }
    return bill;
  }

  Future<void> delete(String id) async {
    await _cancelNotificationsForBill(id);
    await _repository.delete(id);
  }

  Future<List<Bill>> getAll() => _repository.getAll();

  Future<void> _scheduleNotificationsForBill(Bill bill) async {
    if (bill.id == null || bill.isPaid) return;
    if (bill.notificationType == BillNotificationType.none) return;

    final baseId = bill.id.hashCode.abs() % 100000;
    final formattedValue = CurrencyFormatter.format(bill.amountCents);

    // Notificação: 1 dia antes às 09:00
    if (bill.notificationType == BillNotificationType.oneDayBefore ||
        bill.notificationType == BillNotificationType.both) {
      final dayBefore = bill.dueDate.subtract(const Duration(days: 1));
      final scheduledTime = DateTime(
        dayBefore.year,
        dayBefore.month,
        dayBefore.day,
        9,
        0,
      );

      await _notificationService.scheduleNotification(
        id: baseId * 2,
        title: 'Lembrete de Conta a Pagar ⚠️',
        body: '${bill.title} vence amanhã! Valor: $formattedValue',
        scheduledDate: scheduledTime,
      );
    }

    // Notificação: No dia do vencimento às 09:00
    if (bill.notificationType == BillNotificationType.onDay ||
        bill.notificationType == BillNotificationType.both) {
      final scheduledTime = DateTime(
        bill.dueDate.year,
        bill.dueDate.month,
        bill.dueDate.day,
        9,
        0,
      );

      await _notificationService.scheduleNotification(
        id: baseId * 2 + 1,
        title: 'Conta Vencendo Hoje! 🔔',
        body: '${bill.title} vence hoje! Valor: $formattedValue',
        scheduledDate: scheduledTime,
      );
    }
  }

  Future<void> _cancelNotificationsForBill(String id) async {
    final baseId = id.hashCode.abs() % 100000;
    await _notificationService.cancelNotification(baseId * 2);
    await _notificationService.cancelNotification(baseId * 2 + 1);
  }
}

