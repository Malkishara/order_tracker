import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart' hide Order;

import 'order.dart';
import 'orders_repository.dart';

class FirestoreOrdersRepository implements OrdersRepository {
  FirestoreOrdersRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  static const _exportMimeType =
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _orders =>
      _firestore.collection('orders');

  @override
  Stream<List<Order>> watchOrders() async* {
    await _seedIfEmpty();
    yield* _orders.snapshots().map(
      (snapshot) => snapshot.docs
          .map((document) => Order.fromMap(document.id, document.data()))
          .toList(growable: false),
    );
  }

  @override
  Future<List<Order>> fetchOrders() async {
    await _seedIfEmpty();
    final snapshot = await _orders.get();
    return snapshot.docs
        .map((document) => Order.fromMap(document.id, document.data()))
        .toList(growable: false);
  }

  Future<void> _seedIfEmpty() async {
    final existingOrders = await _orders.limit(1).get();
    if (existingOrders.docs.isNotEmpty) return;

    final batch = _firestore.batch();
    for (final order in InMemoryOrdersRepository.sampleOrders) {
      batch.set(_orders.doc(order.id), order.toMap());
    }
    await batch.commit();
  }

  @override
  Future<void> addRemark({
    required String orderId,
    required String remark,
  }) async {
    final text = remark.trim();
    if (text.isEmpty) {
      throw ArgumentError.value(remark, 'remark', 'Remark cannot be empty.');
    }

    await _orders.doc(orderId).update({
      'remarks': FieldValue.arrayUnion([text]),
    });
  }

  @override
  Future<void> saveExport({
    required String fileName,
    required List<int> bytes,
  }) async {
    await _firestore.collection('exports').add({
      'fileName': fileName,
      'contentType': _exportMimeType,
      'bytes': Blob(Uint8List.fromList(bytes)),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
