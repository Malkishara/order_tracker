import 'package:material_ui/material_ui.dart';

import '../data/order.dart';
import 'status_style.dart';

/// One row in an order list.
class OrderCard extends StatelessWidget {
  const OrderCard({required this.order, super.key});

  final Order order;

  void _open(BuildContext context, String route) {
    Navigator.of(context).pushNamed(route, arguments: order.id);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ListTile(
        contentPadding: const EdgeInsets.only(left: 12, right: 4),
        onTap: () => _open(context, '/order-details'),
        title: Text(order.id, style: Theme.of(context).textTheme.bodyMedium),
        subtitle: Text(
          order.customerName,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            StatusPill(status: order.status),
            PopupMenuButton<String>(
              tooltip: 'Order actions',
              onSelected: (route) => _open(context, route),
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: '/order-details',
                  child: Text('View details'),
                ),
                PopupMenuItem(value: '/tracking', child: Text('Track order')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
