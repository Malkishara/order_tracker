import 'package:material_ui/material_ui.dart';

import '../../orders/data/order.dart';

/// Order count, delivery charge and share of each status.
///
/// Shown inside the dashboard shell so the menu and bell stay on top.
class StatusStatisticsView extends StatefulWidget {
  const StatusStatisticsView({
    required this.orders,
    required this.onBack,
    super.key,
  });

  final List<Order> orders;
  final VoidCallback onBack;

  @override
  State<StatusStatisticsView> createState() => _StatusStatisticsViewState();
}

class _StatusStatisticsViewState extends State<StatusStatisticsView> {
  /// Number of statuses listed before "see more".
  static const _collapsedCount = 6;

  var _showAll = false;

  @override
  Widget build(BuildContext context) {
    final statuses = _showAll
        ? OrderStatus.values
        : OrderStatus.values.take(_collapsedCount).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Back',
                onPressed: widget.onBack,
                icon: const Icon(Icons.chevron_left),
              ),
              const Text(
                'Status Statistics',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final status in statuses)
            _StatusCard(
              key: ValueKey(status),
              status: status,
              orders: widget.orders
                  .where((order) => order.status == status)
                  .toList(),
              total: widget.orders.length,
              initiallyExpanded: status == OrderStatus.values.first,
            ),
          TextButton(
            onPressed: () => setState(() => _showAll = !_showAll),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF5BB8F0),
            ),
            child: Column(
              children: [
                Text(_showAll ? 'see less' : 'see more'),
                Icon(
                  _showAll
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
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

/// Circle colour and symbol for each status, following the design.
(Color, IconData) _badge(OrderStatus status) => switch (status) {
  OrderStatus.draft => (const Color(0xFF8172F5), Icons.add),
  OrderStatus.confirmed => (const Color(0xFF28C76F), Icons.check),
  OrderStatus.cancelled => (const Color(0xFFEA5455), Icons.data_usage),
  OrderStatus.delivered => (const Color(0xFF72F2E4), Icons.add),
  OrderStatus.partiallyDelivered => (const Color(0xFF0598D1), Icons.check),
  OrderStatus.rescheduled => (const Color(0xFFFF9F43), Icons.check),
  OrderStatus.failedToDeliver => (
    const Color(0xFFE8701A),
    Icons.priority_high,
  ),
};

class _StatusCard extends StatefulWidget {
  const _StatusCard({
    required this.status,
    required this.orders,
    required this.total,
    required this.initiallyExpanded,
    super.key,
  });

  final OrderStatus status;
  final List<Order> orders;
  final int total;
  final bool initiallyExpanded;

  @override
  State<_StatusCard> createState() => _StatusCardState();
}

class _StatusCardState extends State<_StatusCard> {
  late var _expanded = widget.initiallyExpanded;

  void _toggle() => setState(() => _expanded = !_expanded);

  @override
  Widget build(BuildContext context) {
    final (color, icon) = _badge(widget.status);
    final charge = widget.orders.fold<double>(
      0,
      (sum, order) => sum + order.deliveryCharge,
    );
    final ratio = widget.total == 0
        ? 0
        : (widget.orders.length * 100 / widget.total).round();

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: InkWell(
        onTap: _toggle,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: color,
                    child: Icon(icon, color: Colors.white),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      widget.status.label,
                      style: const TextStyle(
                        color: Color(0xFF5F6368),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (!_expanded)
                    const Padding(
                      padding: EdgeInsets.only(right: 20),
                      child: Icon(Icons.keyboard_arrow_down),
                    ),
                ],
              ),
              if (_expanded) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _Tile(
                        label: 'No of Orders',
                        image: 'order-count',
                        value: '${widget.orders.length}',
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _Tile(
                        label: 'Delivery Charge',
                        image: 'charge',
                        value: charge.toStringAsFixed(2),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const SizedBox(width: 44),
                    Expanded(
                      child: Text(
                        'Ratio   :   $ratio%',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF5F6368),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(
                      width: 44,
                      child: Icon(Icons.keyboard_arrow_up),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.label,
    required this.image,
    required this.value,
  });

  final String label;
  final String image;
  final String value;

  static const _textStyle = TextStyle(
    color: Color(0xFF5F6368),
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFEDF7FE),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label, style: _textStyle),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Image.asset(
                'assets/images/$image.png',
                width: 44,
                height: 44,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) =>
                    const Icon(Icons.image_not_supported_outlined, size: 44),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(value, style: _textStyle),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}