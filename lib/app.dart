import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/sign_in_page.dart';
import 'features/dashboard/presentation/dashboard_page.dart';
import 'features/orders/bloc/orders_bloc.dart';
import 'features/orders/data/firestore_orders_repository.dart';
import 'features/orders/data/orders_repository.dart';
import 'features/orders/presentation/order_details_page.dart';
import 'features/splash/presentation/splash_page.dart';
import 'features/tracking/presentation/tracking_page.dart';

class OrderTrackerApp extends StatefulWidget {
  const OrderTrackerApp({
    this.ordersRepository,
    this.enableMessaging = true,
    super.key,
  });

  final OrdersRepository? ordersRepository;
  final bool enableMessaging;

  @override
  State<OrderTrackerApp> createState() => _OrderTrackerAppState();
}

class _OrderTrackerAppState extends State<OrderTrackerApp> {
  final _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
  StreamSubscription<RemoteMessage>? _foregroundMessages;

  @override
  void initState() {
    super.initState();
    if (widget.enableMessaging &&
        !kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android) {
      _foregroundMessages = FirebaseMessaging.onMessage.listen(
        _showForegroundMessage,
        onError: (Object error) {
          _showMessage('Notification listener error: $error');
        },
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_configureMessaging());
      });
    }
  }

  Future<void> _configureMessaging() async {
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      await messaging.subscribeToTopic('orders');
    } catch (error) {
      if (mounted) _showMessage('Could not set up notifications: $error');
    }
  }

  void _showForegroundMessage(RemoteMessage message) {
    final title = message.notification?.title ?? 'Order update';
    final body =
        message.notification?.body ??
        message.data['message']?.toString() ??
        'An order has been updated.';
    _showMessage('$title: $body');
  }

  void _showMessage(String message) {
    if (!mounted) return;
    _scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    final subscription = _foregroundMessages;
    if (subscription != null) unawaited(subscription.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(create: (_) => DioAuthRepository()),
        RepositoryProvider<OrdersRepository>(
          create: (_) => widget.ordersRepository ?? FirestoreOrdersRepository(),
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
          scaffoldMessengerKey: _scaffoldMessengerKey,
          title: 'Order Tracker',
          theme: AppTheme.light,
          initialRoute: '/',
          routes: {
            '/': (_) => const SplashPage(),
            '/sign-in': (_) => const SignInPage(),
            '/dashboard': (_) => const DashboardPage(),
          },
          onGenerateRoute: (settings) {
            final orderId = settings.arguments;
            if (orderId is! String) return null;
            if (settings.name == '/order-details') {
              return MaterialPageRoute<void>(
                builder: (_) => OrderDetailsPage(orderId: orderId),
                settings: settings,
              );
            }
            if (settings.name == '/tracking') {
              return MaterialPageRoute<void>(
                builder: (_) => TrackingPage(orderId: orderId),
                settings: settings,
              );
            }
            return null;
          },
        ),
      ),
    );
  }
}
