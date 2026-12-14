import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../data/order.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({required this.order, required this.onTap, super.key});

  final Order order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (order.status) {
      OrderStatus.pending => const Color(0xFFB7791F),
      OrderStatus.processing => AppTheme.primary,
      OrderStatus.shipped => const Color(0xFF6B46C1),
      OrderStatus.delivered => const Color(0xFF2F855A),
      OrderStatus.cancelled => const Color(0xFFC53030),
    };

    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: Icon(
            Icons.local_shipping_outlined,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        title: Text(order.customerName),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${order.id}  ·  ${order.destination}'),
              const SizedBox(height: 4),
              Text(
                'LKR ${order.amount.toStringAsFixed(0)}  ·  '
                '${order.paid ? 'Paid' : 'Unpaid'}',
              ),
            ],
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                order.statusLabel,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: statusColor, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 4),
            Icon(Icons.chevron_right, size: 18, color: statusColor),
          ],
        ),
      ),
    );
  }
}
