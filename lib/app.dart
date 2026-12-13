import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/sign_in_page.dart';
import 'features/dashboard/presentation/dashboard_page.dart';
import 'features/orders/bloc/orders_bloc.dart';
import 'features/orders/data/orders_repository.dart';
import 'features/orders/presentation/order_details_page.dart';
import 'features/splash/presentation/splash_page.dart';

class OrderTrackerApp extends StatelessWidget {
  const OrderTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(create: (_) => DioAuthRepository()),
        RepositoryProvider<OrdersRepository>(
          create: (_) => InMemoryOrdersRepository(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (context) => AuthBloc(context.read<AuthRepository>()),
          ),
          BlocProvider<OrdersBloc>(
            create: (context) => OrdersBloc(context.read<OrdersRepository>()),
          ),
        ],
        child: MaterialApp(
          title: 'Order Tracker',
          theme: AppTheme.light,
          initialRoute: '/',
          routes: {
            '/': (_) => const SplashPage(),
            '/sign-in': (_) => const SignInPage(),
            '/dashboard': (_) => const DashboardPage(),
          },
          onGenerateRoute: (settings) {
            if (settings.name == '/tracking' ||
                settings.name == '/order-details') {
              final orderId = settings.arguments;
              if (orderId is String) {
                return MaterialPageRoute<void>(
                  builder: (_) => OrderDetailsPage(orderId: orderId),
                  settings: settings,
                );
              }
            }
            return null;
          },
        ),
      ),
    );
  }
}
