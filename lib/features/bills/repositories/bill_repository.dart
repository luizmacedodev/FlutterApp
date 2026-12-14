import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fluxo_caixa/features/bills/models/bill.dart';

class BillRepository {
  final FirebaseFirestore _firestore;
  final String? userId;

  BillRepository({
    FirebaseFirestore? firestore,
    this.userId,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _collection() {
    final uid = userId;
    if (uid == null || uid.isEmpty) {
      throw StateError('Usuário não autenticado. Não é possível acessar as contas.');
    }
    return _firestore.collection('users').doc(uid).collection('bills');
  }

  Future<String> insert(Bill bill) async {
    final col = _collection();
    final docRef = await col.add(bill.toMap());
    return docRef.id;
  }

  Future<void> update(Bill bill) async {
    assert(bill.id != null, 'Cannot update a bill without an id');
    final col = _collection();
    await col.doc(bill.id).update(bill.toMap());
  }

  Future<void> delete(String id) async {
    final col = _collection();
    await col.doc(id).delete();
  }

  Future<List<Bill>> getAll() async {
    final uid = userId;
    if (uid == null || uid.isEmpty) return [];
    final col = _collection();
    final snapshot = await col.orderBy('due_date', descending: false).get();
    return snapshot.docs
        .map((doc) => Bill.fromMap(doc.data(), doc.id))
        .toList();
  }
}

