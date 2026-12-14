import 'package:flutter_map/flutter_map.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:order_tracker/app.dart';
import 'package:order_tracker/features/orders/data/orders_repository.dart';

void main() {
  testWidgets('merchant views order route map and logs out', (tester) async {
    await tester.pumpWidget(
      OrderTrackerApp(
        ordersRepository: InMemoryOrdersRepository(),
        enableMessaging: false,
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Enter your email'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'merchant@demo.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'Demo@1234');
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();

    expect(find.text('Orders Statistics'), findsOneWidget);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My Orders'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All Orders'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ORD-LK-2401'));
    await tester.pumpAndSettle();
    expect(find.text('View Order Details'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Order actions').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Track order'));
    await tester.pumpAndSettle();
    expect(find.byType(FlutterMap), findsOneWidget);
    expect(find.text('Current position'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your email'), findsOneWidget);
  });
}