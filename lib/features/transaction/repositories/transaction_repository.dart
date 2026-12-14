import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:fluxo_caixa/features/transaction/models/transaction.dart';
import 'package:fluxo_caixa/features/transaction/models/transaction_type.dart';

class TransactionRepository {
  final FirebaseFirestore _firestore;
  final String? userId;

  TransactionRepository({
    FirebaseFirestore? firestore,
    this.userId,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _collection() {
    final uid = userId;
    if (uid == null || uid.isEmpty) {
      throw StateError('Usuário não autenticado. Não é possível acessar as transações.');
    }
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('transactions');
  }

  Future<String> insert(Transaction transaction) async {
    final col = _collection();
    final docRef = await col.add(transaction.toMap());
    return docRef.id;
  }

  Future<void> update(Transaction transaction) async {
    assert(transaction.id != null, 'Cannot update a transaction without an id');
    final col = _collection();
    await col.doc(transaction.id).update(transaction.toMap());
  }

  Future<void> delete(String id) async {
    final col = _collection();
    await col.doc(id).delete();
  }

  Future<Transaction?> getById(String id) async {
    final col = _collection();
    final doc = await col.doc(id).get();
    if (!doc.exists || doc.data() == null) return null;
    return Transaction.fromMap(doc.data()!, doc.id);
  }

  Future<List<Transaction>> getAll() async {
    final uid = userId;
    if (uid == null || uid.isEmpty) return [];
    final col = _collection();
    final snapshot = await col.orderBy('date', descending: true).get();
    return snapshot.docs
        .map((doc) => Transaction.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<List<Transaction>> getByDateRange(
    DateTime start,
    DateTime end, {
    TransactionType? type,
    String? category,
  }) async {
    final uid = userId;
    if (uid == null || uid.isEmpty) return [];
    final col = _collection();
    Query<Map<String, dynamic>> query = col
        .where('date', isGreaterThanOrEqualTo: start.toIso8601String())
        .where('date', isLessThanOrEqualTo: end.toIso8601String())
        .orderBy('date', descending: true);

    if (type != null) {
      query = query.where('type', isEqualTo: type.name);
    }

    if (category != null) {
      query = query.where('category', isEqualTo: category);
    }

    final snapshot = await query.get();
    return snapshot.docs
        .map((doc) => Transaction.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<List<Transaction>> getRecent(int limit) async {
    final uid = userId;
    if (uid == null || uid.isEmpty) return [];
    final col = _collection();
    final snapshot = await col
        .orderBy('date', descending: true)
        .limit(limit)
        .get();
    return snapshot.docs
        .map((doc) => Transaction.fromMap(doc.data(), doc.id))
        .toList();
  }
}
