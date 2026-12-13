import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:order_tracker/features/dashboard/presentation/dashboard_page.dart';
import 'package:order_tracker/features/orders/data/order.dart';
import 'package:order_tracker/features/orders/data/orders_repository.dart';

void main() {
  testWidgets('statistics fit a phone screen with enlarged system text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 667);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sampleOrders = await InMemoryOrdersRepository().fetchOrders();
    final orders = [
      _withAmount(sampleOrders.first, 9999999999999),
      ...sampleOrders.skip(1),
    ];

    for (final textScale in [1.0, 2.0]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(textScale)),
              child: Scaffold(
                body: DashboardOverview(
                  orders: orders,
                  onExport: () {},
                  isExporting: false,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      for (final label in [
        'Total orders',
        'Order value',
        'Paid',
        'Outstanding',
      ]) {
        expect(find.text(label), findsOneWidget);
      }

      final grid = tester.widget<GridView>(find.byType(GridView));
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.mainAxisExtent, 130);
    }
  });
}

Order _withAmount(Order order, double amount) {
  return Order(
    id: order.id,
    customerName: order.customerName,
    destination: order.destination,
    carrier: order.carrier,
    status: order.status,
    estimatedDelivery: order.estimatedDelivery,
    amount: amount,
    paid: order.paid,
    remarks: order.remarks,
    routePoints: order.routePoints,
    currentPosition: order.currentPosition,
  );
}
