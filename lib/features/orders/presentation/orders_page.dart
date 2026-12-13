import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_message_view.dart';
import '../data/order.dart';
import 'order_card.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({required this.orders, super.key});

  final List<Order> orders;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: OrderStatus.values.length,
      child: Column(
        children: [
          TabBar(
            isScrollable: true,
            tabs: [
              for (final status in OrderStatus.values)
                Tab(
                  text:
                      '${status.label} '
                      '(${orders.where((order) => order.status == status).length})',
                ),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                for (final status in OrderStatus.values)
                  _StatusOrderList(
                    status: status,
                    orders: orders
                        .where((order) => order.status == status)
                        .toList(),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusOrderList extends StatelessWidget {
  const _StatusOrderList({required this.status, required this.orders});

  final OrderStatus status;
  final List<Order> orders;

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return AppMessageView(
        icon: Icons.inventory_2_outlined,
        title: 'No ${status.label.toLowerCase()} orders',
        message: 'Orders with this status will appear here.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return OrderCard(
          order: order,
          onTap: () =>
              Navigator.of(context)
                  .pushNamed('/order-details', arguments: order.id),
        );
      },
    );
  }
}
