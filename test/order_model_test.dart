import 'package:flutter_test/flutter_test.dart';
import 'package:order_tracker/features/orders/data/order.dart';
import 'package:order_tracker/features/orders/data/orders_repository.dart';

void main() {
  test('order map round-trip preserves Firestore fields', () async {
    final order = (await InMemoryOrdersRepository().fetchOrders()).first;
    final restored = Order.fromMap(order.id, order.toMap());

    expect(restored.id, order.id);
    expect(restored.status, order.status);
    expect(restored.amount, order.amount);
    expect(restored.paid, order.paid);
    expect(restored.remarks, order.remarks);
    expect(
      restored.routePoints.first.location,
      order.routePoints.first.location,
    );
    expect(restored.currentPosition?.latitude, order.currentPosition?.latitude);
  });
}
