import 'package:material_ui/material_ui.dart';

import '../data/order.dart';
import 'order_list_page.dart';

/// "My Orders": one card for all orders and one for each status.
class OrdersPage extends StatelessWidget {
  const OrdersPage({required this.orders, super.key});

  final List<Order> orders;

  /// Icon exported from the design for each card; null means all orders.
  static String _icon(OrderStatus? status) => switch (status) {
    null => 'money-bag',
    OrderStatus.draft => 'money-exchange',
    OrderStatus.confirmed => 'tax',
    OrderStatus.cancelled => 'analytics',
    OrderStatus.delivered => 'coins',
    OrderStatus.partiallyDelivered => 'approval',
    OrderStatus.rescheduled => 'coins',
    OrderStatus.failedToDeliver => 'approval',
  };

  @override
  Widget build(BuildContext context) {
    final filters = <OrderStatus?>[null, ...OrderStatus.values];
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(28, 16, 28, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 30,
        mainAxisSpacing: 24,
        mainAxisExtent: 144,
      ),
      itemCount: filters.length,
      itemBuilder: (context, index) {
        final status = filters[index];
        final count = status == null
            ? orders.length
            : orders.where((order) => order.status == status).length;

        return _OrderGroupCard(
          icon: _icon(status),
          count: count,
          label: status?.label ?? 'All Orders',
          // The first two cards show the count beside the icon.
          sideBySide: index < 2,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => OrderListPage(status: status),
            ),
          ),
        );
      },
    );
  }
}

class _OrderGroupCard extends StatelessWidget {
  const _OrderGroupCard({
    required this.icon,
    required this.count,
    required this.label,
    required this.sideBySide,
    required this.onTap,
  });

  final String icon;
  final int count;
  final String label;
  final bool sideBySide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);
    final image = Image.asset(
      'assets/images/$icon.png',
      width: 52,
      height: 52,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) =>
          const Icon(Icons.image_not_supported_outlined, size: 52),
    );
    final number = Text(
      '$count',
      style: const TextStyle(
        color: Colors.black,
        fontSize: 20,
        fontWeight: FontWeight.w800,
      ),
    );

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: radius),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: 128,
              child: Column(
                children: [
                  if (sideBySide)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [image, const SizedBox(width: 12), number],
                    )
                  else ...[
                    image,
                    const SizedBox(height: 8),
                    number,
                  ],
                  SizedBox(height: sideBySide ? 12 : 4),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF77727A),
                      fontSize: 15,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}