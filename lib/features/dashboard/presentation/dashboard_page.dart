import 'package:material_ui/material_ui.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_message_view.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../orders/bloc/orders_bloc.dart';
import '../../orders/data/order.dart';
import '../../orders/presentation/orders_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  var _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    context.read<OrdersBloc>().add(OrdersRequested());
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
            if (state.exportStatus == OrderExportStatus.complete) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Excel file is ready to share.')),
              );
            } else if (state.exportStatus == OrderExportStatus.failure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.exportError ?? 'Excel export failed.'),
                ),
              );
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: Text(_selectedIndex == 0 ? 'Dashboard' : 'Orders'),
          actions: [
            BlocBuilder<OrdersBloc, OrdersState>(
              builder: (context, state) => IconButton(
                tooltip: 'Download Excel',
                onPressed:
                    state.status == OrdersStatus.loaded &&
                        state.orders.isNotEmpty &&
                        state.exportStatus != OrderExportStatus.exporting
                    ? () => context.read<OrdersBloc>().add(
                        OrdersExportRequested(),
                      )
                    : null,
                icon: state.exportStatus == OrderExportStatus.exporting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.download_outlined),
              ),
            ),
            IconButton(
              tooltip: 'Refresh orders',
              onPressed: () =>
                  context.read<OrdersBloc>().add(OrdersRequested()),
              icon: const Icon(Icons.refresh),
            ),
            IconButton(
              tooltip: 'Log out',
              onPressed: () =>
                  context.read<AuthBloc>().add(AuthLogoutRequested()),
              icon: const Icon(Icons.logout),
            ),
          ],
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

            return IndexedStack(
              index: _selectedIndex,
              children: [
                DashboardOverview(
                  orders: state.orders,
                  isExporting:
                      state.exportStatus == OrderExportStatus.exporting,
                  onExport: () =>
                      context.read<OrdersBloc>().add(OrdersExportRequested()),
                ),
                OrdersPage(orders: state.orders),
              ],
            );
          },
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() => _selectedIndex = index);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.space_dashboard_outlined),
              selectedIcon: Icon(Icons.space_dashboard),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'Orders',
            ),
          ],
        ),
      ),
    );
  }
}

class DashboardOverview extends StatelessWidget {
  const DashboardOverview({
    required this.orders,
    required this.onExport,
    required this.isExporting,
    super.key,
  });

  final List<Order> orders;
  final VoidCallback onExport;
  final bool isExporting;

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return const AppMessageView(
        icon: Icons.inventory_2_outlined,
        title: 'No orders yet',
        message: 'New customer orders will appear here.',
      );
    }

    final activeOrders = orders
        .where((order) => order.status != OrderStatus.cancelled)
        .toList();
    final orderValue = activeOrders.fold<double>(
      0,
      (sum, order) => sum + order.amount,
    );
    final paidValue = activeOrders
        .where((order) => order.paid)
        .fold<double>(0, (sum, order) => sum + order.amount);
    final outstandingValue = activeOrders
        .where((order) => !order.paid)
        .fold<double>(0, (sum, order) => sum + order.amount);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        Text(
          'Good day',
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          'Here is how your business is doing.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        GradientButton(
          height: 48,
          onPressed: isExporting ? null : onExport,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isExporting)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              else
                const Icon(Icons.download_outlined, color: Colors.white),
              const SizedBox(width: 8),
              const Text(
                'Download Excel',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        GridView(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 130,
          ),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _StatisticCard(
              label: 'Total orders',
              value: '${orders.length}',
              icon: Icons.receipt_long_outlined,
              color: AppTheme.primary,
            ),
            _StatisticCard(
              label: 'Order value',
              value: _formatLkr(orderValue),
              icon: Icons.account_balance_wallet_outlined,
              color: const Color(0xFF6B46C1),
            ),
            _StatisticCard(
              label: 'Paid',
              value: _formatLkr(paidValue),
              icon: Icons.check_circle_outline,
              color: const Color(0xFF2F855A),
            ),
            _StatisticCard(
              label: 'Outstanding',
              value: _formatLkr(outstandingValue),
              icon: Icons.pending_outlined,
              color: const Color(0xFFB7791F),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          'Orders by status',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                SizedBox(
                  height: 190,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 3,
                      centerSpaceRadius: 38,
                      sections: [
                        for (final status in OrderStatus.values)
                          if (orders.any((order) => order.status == status))
                            PieChartSectionData(
                              value: orders
                                  .where((order) => order.status == status)
                                  .length
                                  .toDouble(),
                              color: _statusColor(status),
                              title:
                                  '${orders.where((order) => order.status == status).length}',
                              radius: 65,
                              titleStyle: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final itemWidth = (constraints.maxWidth - 12) / 2;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        for (final status in OrderStatus.values)
                          SizedBox(
                            width: itemWidth,
                            child: _StatusLegend(
                              status: status,
                              count: orders
                                  .where((order) => order.status == status)
                                  .length,
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatisticCard extends StatelessWidget {
  const _StatisticCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    maxLines: 1,
                    softWrap: false,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusLegend extends StatelessWidget {
  const _StatusLegend({required this.status, required this.count});

  final OrderStatus status;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: _statusColor(status),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(child: Text('${status.label} ($count)', softWrap: true)),
      ],
    );
  }
}

Color _statusColor(OrderStatus status) {
  return switch (status) {
    OrderStatus.pending => const Color(0xFFB7791F),
    OrderStatus.processing => AppTheme.primary,
    OrderStatus.shipped => const Color(0xFF6B46C1),
    OrderStatus.delivered => const Color(0xFF2F855A),
    OrderStatus.cancelled => const Color(0xFFC53030),
  };
}

String _formatLkr(double amount) => 'LKR ${amount.toStringAsFixed(0)}';
