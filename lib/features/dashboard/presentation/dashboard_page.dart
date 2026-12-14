import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_message_view.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../orders/bloc/orders_bloc.dart';
import '../../orders/data/order.dart';
import '../../orders/presentation/orders_page.dart';
import 'status_statistics_page.dart';

/// Signed-in shell with a drawer: Dashboard and My Orders.
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  var _selectedIndex = 0;
  var _showStatus = false;

  @override
  void initState() {
    super.initState();
    context.read<OrdersBloc>().add(OrdersRequested());
  }

  void _select(int index) {
    Navigator.of(context).pop(); // Close the drawer.
    setState(() {
      _selectedIndex = index;
      _showStatus = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state.status == AuthStatus.unauthenticated) {
              Navigator.of(context)
                  .pushNamedAndRemoveUntil('/sign-in', (route) => false);
            }
          },
        ),
        BlocListener<OrdersBloc, OrdersState>(
          listenWhen: (previous, current) =>
              previous.exportStatus != current.exportStatus,
          listener: (context, state) {
            final message = switch (state.exportStatus) {
              OrderExportStatus.complete => 'Excel file is ready.',
              OrderExportStatus.failure =>
                state.exportError ?? 'Excel export failed.',
              _ => null,
            };
            if (message != null) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(message)));
            }
          },
        ),
      ],
      // The system back button leaves Status Statistics first.
      child: PopScope(
        canPop: !_showStatus,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) setState(() => _showStatus = false);
        },
        child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          centerTitle: true,
          title: _showStatus
              ? null
              : Text(
                  _selectedIndex == 0 ? 'Dashboard' : 'My Orders',
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
          actions: [
            IconButton(
              tooltip: 'Notifications',
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Order updates arrive as notifications.'),
                ),
              ),
              icon: const Icon(Icons.notifications_none),
            ),
          ],
        ),
        drawer: Drawer(
          child: SafeArea(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.space_dashboard_outlined),
                  title: const Text('Dashboard'),
                  selected: _selectedIndex == 0,
                  onTap: () => _select(0),
                ),
                ListTile(
                  leading: const Icon(Icons.receipt_long_outlined),
                  title: const Text('My Orders'),
                  selected: _selectedIndex == 1,
                  onTap: () => _select(1),
                ),
                const Spacer(),
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text('Log out'),
                  onTap: () {
                    Navigator.of(context).pop();
                    context.read<AuthBloc>().add(AuthLogoutRequested());
                  },
                ),
              ],
            ),
          ),
        ),
        body: BlocBuilder<OrdersBloc, OrdersState>(
          builder: (context, state) {
            if (state.status == OrdersStatus.initial ||
                state.status == OrdersStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.status == OrdersStatus.failure) {
              return AppMessageView(
                icon: Icons.cloud_off_outlined,
                title: 'Orders unavailable',
                message: state.errorMessage ?? 'Please try again.',
                actionLabel: 'Try again',
                onAction: () =>
                    context.read<OrdersBloc>().add(OrdersRequested()),
              );
            }
            if (_selectedIndex == 1) return OrdersPage(orders: state.orders);
            if (_showStatus) {
              return StatusStatisticsView(
                orders: state.orders,
                onBack: () => setState(() => _showStatus = false),
              );
            }
            return DashboardOverview(
              orders: state.orders,
              onShowStatusDetails: () => setState(() => _showStatus = true),
            );
          },
        ),
        ),
      ),
    );
  }
}

/// Order, finance and status statistics.
class DashboardOverview extends StatelessWidget {
  const DashboardOverview({
    required this.orders,
    required this.onShowStatusDetails,
    super.key,
  });

  final List<Order> orders;
  final VoidCallback onShowStatusDetails;

  double _invoiceTotal(bool Function(Order) include) => orders
      .where((order) => order.status != OrderStatus.cancelled)
      .where(include)
      .fold<double>(0, (sum, order) => sum + order.amount);

  @override
  Widget build(BuildContext context) {
    final deliveryCharge = orders.fold<double>(
      0,
      (sum, order) => sum + order.deliveryCharge,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StatisticsCard(
            title: 'Orders Statistics',
            rows: [
              [
                _Statistic(
                  'money-bag',
                  compactNumber(orders.length.toDouble()),
                  'Orders Count',
                ),
                _Statistic(
                  'money-exchange',
                  compactNumber(deliveryCharge),
                  'Total Delivery Charge',
                ),
              ],
            ],
          ),
          _StatisticsCard(
            title: 'Finance Statistics',
            rows: [
              [
                _Statistic(
                  'tax',
                  compactNumber(_invoiceTotal((order) => true)),
                  'Invoice value',
                ),
                _Statistic(
                  'analytics',
                  compactNumber(
                    _invoiceTotal(
                      (o) => o.invoiceStatus == InvoiceStatus.pending,
                    ),
                  ),
                  'Pending Invoice',
                ),
              ],
              [
                _Statistic(
                  'coins',
                  compactNumber(_invoiceTotal((order) => order.paid)),
                  'Paid Invoice value',
                ),
                _Statistic(
                  'approval',
                  compactNumber(
                    _invoiceTotal(
                      (o) => o.invoiceStatus == InvoiceStatus.approved,
                    ),
                  ),
                  'Approved Invoice',
                ),
              ],
            ],
          ),
          _StatusStatisticsCard(onTap: onShowStatusDetails),
          const SizedBox(height: 56),
          const Text(
            'Powered by curfox.lk',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Color(0xFF8A8F98),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shortens large numbers, for example 3100 becomes 3.1k.
String compactNumber(double value) {
  if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
  if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}k';
  return value.toStringAsFixed(0);
}

/// An icon exported from the design, stored in assets/images.
class _DesignIcon extends StatelessWidget {
  const _DesignIcon(this.name);

  final String name;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/$name.png',
      width: 44,
      height: 44,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
      // Keeps the layout intact if a file is missing or misnamed.
      errorBuilder: (_, _, _) => const Icon(
        Icons.image_not_supported_outlined,
        size: 44,
        color: AppTheme.accent,
      ),
    );
  }
}

class _StatisticsCard extends StatelessWidget {
  const _StatisticsCard({required this.title, required this.rows});

  final String title;
  final List<List<_Statistic>> rows;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 16),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            for (final row in rows)
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [for (final item in row) Expanded(child: item)],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Statistic extends StatelessWidget {
  const _Statistic(this.icon, this.value, this.label);

  final String icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _DesignIcon(icon),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF6B6F76),
                  fontSize: 15,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusStatisticsCard extends StatelessWidget {
  const _StatusStatisticsCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: radius),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.fromLTRB(32, 10, 28, 10),
          child: Row(
            children: [
              _DesignIcon('order'),
              SizedBox(width: 28),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Status Statistics',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'show details',
                      textAlign: TextAlign.right,
                      style: TextStyle(color: Color(0xFF6FCBEF), fontSize: 15),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}