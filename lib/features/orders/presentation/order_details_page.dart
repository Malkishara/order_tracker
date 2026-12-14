import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../bloc/orders_bloc.dart';
import '../data/order.dart';

/// Order details in a white sheet, followed by history and remark tabs.
class OrderDetailsPage extends StatefulWidget {
  const OrderDetailsPage({required this.orderId, super.key});

  final String orderId;

  @override
  State<OrderDetailsPage> createState() => _OrderDetailsPageState();
}

class _OrderDetailsPageState extends State<OrderDetailsPage> {
  var _showHistory = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFB0B6BD),
      body: SafeArea(
        child: Container(
          margin: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Material(
            color: Colors.transparent,
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ),
                Expanded(
                  child: BlocBuilder<OrdersBloc, OrdersState>(
                    builder: (context, state) {
                      final matches = state.orders.where(
                        (item) => item.id == widget.orderId,
                      );
                      if (matches.isEmpty) {
                        return const Center(child: Text('Order not found.'));
                      }
                      final order = matches.first;
                      return _showHistory
                          ? _HistoryTabs(order: order)
                          : _Summary(
                              order: order,
                              onMore: () =>
                                  setState(() => _showHistory = true),
                            );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.order, required this.onMore});

  final Order order;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        Text(
          'View Order Details',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        _TimelineItem(
          title: order.id,
          lines: [
            'COD: LKR ${order.amount.toStringAsFixed(2)}',
            'Delivery charge: LKR ${order.deliveryCharge.toStringAsFixed(2)}',
            'Status: ${order.statusLabel}',
            'Estimated delivery: ${order.estimatedDelivery}',
          ],
        ),
        _TimelineItem(
          title: 'Merchant Details',
          lines: [
            'Demo Merchant',
            'Origin: ${order.warehouse?.location ?? 'Not available'}',
          ],
        ),
        _TimelineItem(
          title: 'Customer Details',
          lines: [
            order.customerName,
            'Destination: ${order.destination}',
            'Carrier: ${order.carrier}',
          ],
          isLast: true,
        ),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context)
              .pushNamed('/tracking', arguments: order.id),
          icon: const Icon(Icons.map_outlined),
          label: const Text('Track order'),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: onMore,
          icon: const Icon(Icons.keyboard_double_arrow_down),
          label: const Text('History and remarks'),
        ),
      ],
    );
  }
}

class _HistoryTabs extends StatelessWidget {
  const _HistoryTabs({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          const TabBar(
            labelPadding: EdgeInsets.symmetric(horizontal: 4),
            tabs: [
              Tab(text: 'Order History'),
              Tab(text: 'Invoice History'),
              Tab(text: 'General Remark'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _Timeline(entries: _orderHistory(order)),
                _Timeline(entries: _invoiceHistory(order)),
                _Remarks(order: order),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Newest first. Built from the current status, as no dated log is stored.
List<(String, String)> _orderHistory(Order order) {
  final origin = order.warehouse?.location ?? 'Warehouse';
  return [
    if (order.status != OrderStatus.draft)
      (
        order.statusLabel.toUpperCase(),
        order.currentPosition?.location ?? origin,
      ),
    if (order.status != OrderStatus.draft &&
        order.status != OrderStatus.confirmed &&
        order.status != OrderStatus.cancelled)
      ('CONFIRMED', origin),
    ('DRAFT', origin),
  ];
}

List<(String, String)> _invoiceHistory(Order order) {
  final amount = 'LKR ${order.amount.toStringAsFixed(2)}';
  return [
    if (order.invoiceStatus == InvoiceStatus.approved) ('Approved', amount),
    if (order.paid) ('Paid', amount),
    ('Pending', amount),
  ];
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.entries});

  final List<(String, String)> entries;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (var i = 0; i < entries.length; i++)
          _TimelineItem(
            title: entries[i].$1,
            lines: [entries[i].$2],
            isLast: i == entries.length - 1,
          ),
      ],
    );
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.title,
    required this.lines,
    this.isLast = false,
  });

  final String title;
  final List<String> lines;
  final bool isLast;

  static const _blue = Color(0xFF3FBDF1);

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              const Icon(Icons.circle, size: 12, color: _blue),
              if (!isLast)
                Expanded(child: Container(width: 2, color: _blue)),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppTheme.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  for (final line in lines) Text(line),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Remarks extends StatefulWidget {
  const _Remarks({required this.order});

  final Order order;

  @override
  State<_Remarks> createState() => _RemarksState();
}

class _RemarksState extends State<_Remarks> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    context.read<OrdersBloc>().add(
      OrderRemarkAdded(orderId: widget.order.id, remark: text),
    );
    _controller.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final remarks = widget.order.remarks;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: _controller,
          maxLength: 300,
          onSubmitted: (_) => _add(),
          decoration: InputDecoration(
            labelText: 'Add a remark',
            suffixIcon: IconButton(
              tooltip: 'Save remark',
              onPressed: _add,
              icon: const Icon(Icons.send),
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (remarks.isEmpty) const Text('No remarks yet.'),
        for (var i = 0; i < remarks.length; i++)
          _TimelineItem(
            title: 'Remark ${i + 1}',
            lines: [remarks[i]],
            isLast: i == remarks.length - 1,
          ),
      ],
    );
  }
}
