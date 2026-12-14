import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:order_tracker/features/dashboard/presentation/dashboard_page.dart';
import 'package:order_tracker/features/orders/data/orders_repository.dart';

void main() {
  test('large numbers are shortened', () {
    expect(compactNumber(950), '950');
    expect(compactNumber(3100), '3.1k');
    expect(compactNumber(2500000), '2.5M');
  });

  testWidgets('dashboard fits a phone with enlarged system text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 667);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final orders = await InMemoryOrdersRepository().fetchOrders();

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
                  onShowStatusDetails: () {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      for (final label in [
        'Orders Statistics',
        'Finance Statistics',
        'Status Statistics',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
    }
  });
}
