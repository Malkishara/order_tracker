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
    expect(find.text('Welcome back'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'merchant@demo.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'Demo@1234');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Good day'), findsOneWidget);
    expect(find.text('Total orders'), findsOneWidget);

    await tester.tap(find.text('Orders').last);
    await tester.pumpAndSettle();
    expect(find.text('Pending (2)'), findsOneWidget);
    expect(find.text('Nimal Perera'), findsOneWidget);

    await tester.tap(find.text('Nimal Perera'));
    await tester.pumpAndSettle();
    expect(find.text('Order details'), findsOneWidget);
    expect(find.text('Kandy warehouse'), findsWidgets);
    expect(find.text('Current position'), findsOneWidget);
    expect(find.text('Destination'), findsWidgets);
    expect(find.byType(FlutterMap), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Log out'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });
}
