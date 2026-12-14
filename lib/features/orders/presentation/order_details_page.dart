import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/widgets/app_message_view.dart';
import '../bloc/orders_bloc.dart';
import '../data/order.dart';

class OrderDetailsPage extends StatelessWidget {
  const OrderDetailsPage({required this.orderId, super.key});

  final String orderId;

  Future<void> _addRemark(BuildContext context) async {
    final remark = await showDialog<String>(
      context: context,
      builder: (_) => const _AddRemarkDialog(),
    );
    if (remark == null || remark.trim().isEmpty || !context.mounted) return;
    context.read<OrdersBloc>().add(
      OrderRemarkAdded(orderId: orderId, remark: remark),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order details')),
      body: BlocConsumer<OrdersBloc, OrdersState>(
        listener: (context, state) {
          if (state.status == OrdersStatus.failure &&
              state.errorMessage != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
        },
        builder: (context, state) {
          if (state.status == OrdersStatus.initial ||
              state.status == OrdersStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          Order? order;
          for (final item in state.orders) {
            if (item.id == orderId) {
              order = item;
              break;
            }
          }
          if (order == null) {
            return AppMessageView(
              icon: state.status == OrdersStatus.failure
                  ? Icons.cloud_off_outlined
                  : Icons.search_off_outlined,
              title: state.status == OrdersStatus.failure
                  ? 'Order unavailable'
                  : 'Order not found',
              message:
                  state.errorMessage ?? 'This order is no longer available.',
              actionLabel: state.status == OrdersStatus.failure
                  ? 'Try again'
                  : null,
              onAction: state.status == OrdersStatus.failure
                  ? () => context.read<OrdersBloc>().add(OrdersRequested())
                  : null,
            );
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.id,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        order.customerName,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 16),
                      _OrderDetailRow(
                        icon: Icons.place_outlined,
                        label: 'Destination',
                        value: order.destination,
                      ),
                      _OrderDetailRow(
                        icon: Icons.local_shipping_outlined,
                        label: 'Carrier',
                        value: order.carrier,
                      ),
                      _OrderDetailRow(
                        icon: Icons.schedule_outlined,
                        label: 'Estimated delivery',
                        value: order.estimatedDelivery,
                      ),
                      _OrderDetailRow(
                        icon: Icons.payments_outlined,
                        label: 'Order amount',
                        value: 'LKR ${order.amount.toStringAsFixed(2)}',
                      ),
                      _OrderDetailRow(
                        icon: order.paid
                            ? Icons.check_circle_outline
                            : Icons.pending_outlined,
                        label: 'Payment',
                        value: order.paid ? 'Paid' : 'Unpaid',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _RouteCard(order: order),
              const SizedBox(height: 16),
              _RemarksCard(
                remarks: order.remarks,
                onAddRemark: () => _addRemark(context),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AddRemarkDialog extends StatefulWidget {
  const _AddRemarkDialog();

  @override
  State<_AddRemarkDialog> createState() => _AddRemarkDialogState();
}

class _AddRemarkDialogState extends State<_AddRemarkDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add a remark'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        minLines: 2,
        maxLines: 5,
        maxLength: 300,
        decoration: const InputDecoration(
          hintText: 'Add a note about this order',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: const Text('Save remark'),
        ),
      ],
    );
  }
}

class _OrderDetailRow extends StatelessWidget {
  const _OrderDetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.bodySmall),
                Text(value, style: Theme.of(context).textTheme.bodyLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RouteCard extends StatelessWidget {
  const _RouteCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final routePoints = order.routePoints;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Route', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            SizedBox(
              height: 240,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _OrderRouteMap(order: order),
              ),
            ),
            const SizedBox(height: 12),
            if (routePoints.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: Text('No route information available.'),
              )
            else
              for (var index = 0; index < routePoints.length; index++)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    index == routePoints.length - 1
                        ? Icons.location_on_outlined
                        : Icons.circle_outlined,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  title: Text(routePoints[index].location),
                  subtitle: Text(
                    '${routePoints[index].latitude.toStringAsFixed(4)}, '
                    '${routePoints[index].longitude.toStringAsFixed(4)}',
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _OrderRouteMap extends StatelessWidget {
  const _OrderRouteMap({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final route = order.routePoints
        .map((point) => LatLng(point.latitude, point.longitude))
        .toList();
    final warehouse = order.warehouse;
    final destination = order.destinationPoint;
    final position = order.currentPosition;
    final pins = [
      if (warehouse != null)
        _MapPin(
          point: warehouse,
          label: 'Warehouse',
          color: Theme.of(context).colorScheme.primary,
        ),
      if (destination != null)
        _MapPin(
          point: destination,
          label: 'Destination',
          color: const Color(0xFF2F855A),
        ),
      if (position != null)
        _MapPin(
          point: position,
          label: 'Current position',
          color: const Color(0xFFC53030),
        ),
    ];
    final pinGroups = <List<_MapPin>>[];
    for (final pin in pins) {
      final groupIndex = pinGroups.indexWhere(
        (group) =>
            group.first.point.latitude == pin.point.latitude &&
            group.first.point.longitude == pin.point.longitude,
      );
      if (groupIndex == -1) {
        pinGroups.add([pin]);
      } else {
        pinGroups[groupIndex].add(pin);
      }
    }
    final visiblePoints = [
      ...route,
      if (position != null) LatLng(position.latitude, position.longitude),
    ];
    final coordinates = visiblePoints.isEmpty
        ? const [LatLng(7.8731, 80.7718)]
        : visiblePoints;

    return FlutterMap(
      options: MapOptions(
        initialCameraFit: CameraFit.coordinates(
          coordinates: coordinates,
          padding: const EdgeInsets.all(48),
          maxZoom: 12,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.imh.order_tracker',
        ),
        if (route.length > 1)
          PolylineLayer(
            polylines: [
              Polyline(
                points: route,
                color: Theme.of(context).colorScheme.primary,
                strokeWidth: 4,
              ),
            ],
          ),
        MarkerLayer(
          markers: [for (final group in pinGroups) _routeMarker(group)],
        ),
        SimpleAttributionLayer.singleLink(text: '© OpenStreetMap contributors'),
      ],
    );
  }

  Marker _routeMarker(List<_MapPin> pins) {
    return Marker(
      point: LatLng(pins.first.point.latitude, pins.first.point.longitude),
      width: 132,
      height: pins.length * 22 + 4,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final pin in pins)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.location_on, color: pin.color, size: 18),
                  Flexible(
                    child: Text(
                      pin.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _MapPin {
  const _MapPin({
    required this.point,
    required this.label,
    required this.color,
  });

  final RoutePoint point;
  final String label;
  final Color color;
}

class _RemarksCard extends StatelessWidget {
  const _RemarksCard({required this.remarks, required this.onAddRemark});

  final List<String> remarks;
  final VoidCallback onAddRemark;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Remarks', style: Theme.of(context).textTheme.titleLarge),
                TextButton.icon(
                  onPressed: onAddRemark,
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                ),
              ],
            ),
            if (remarks.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('No remarks yet. Add the first note.'),
              )
            else
              for (final remark in remarks)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.sticky_note_2_outlined),
                  title: Text(remark),
                ),
          ],
        ),
      ),
    );
  }
}
