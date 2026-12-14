import 'package:material_ui/material_ui.dart';

import '../data/order.dart';

/// Colour and icon used for each status across the app.
extension OrderStatusStyle on OrderStatus {
  Color get color => switch (this) {
    OrderStatus.draft => const Color(0xFF7C6FF0),
    OrderStatus.confirmed => const Color(0xFF0598D1),
    OrderStatus.cancelled => const Color(0xFFE5484D),
    OrderStatus.delivered => const Color(0xFF23A55A),
    OrderStatus.partiallyDelivered => const Color(0xFF14B8A6),
    OrderStatus.rescheduled => const Color(0xFFF59E3D),
    OrderStatus.failedToDeliver => const Color(0xFFE8701A),
  };

  IconData get icon => switch (this) {
    OrderStatus.draft => Icons.edit_outlined,
    OrderStatus.confirmed => Icons.check,
    OrderStatus.cancelled => Icons.close,
    OrderStatus.delivered => Icons.done_all,
    OrderStatus.partiallyDelivered => Icons.incomplete_circle,
    OrderStatus.rescheduled => Icons.update,
    OrderStatus.failedToDeliver => Icons.priority_high,
  };
}

/// Pale rounded label showing an order's status.
class StatusPill extends StatelessWidget {
  const StatusPill({required this.status, super.key});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: status.color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
