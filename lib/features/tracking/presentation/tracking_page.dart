import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../orders/bloc/orders_bloc.dart';
import '../../orders/data/order.dart';
import '../../orders/presentation/status_style.dart';

/// Shows where an order is on its way to the customer.
class TrackingPage extends StatelessWidget {
  const TrackingPage({required this.orderId, super.key});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Track order')),
      body: BlocBuilder<OrdersBloc, OrdersState>(
        builder: (context, state) {
          final matches = state.orders.where((item) => item.id == orderId);
          if (matches.isEmpty) {
            return const Center(child: Text('Order not found.'));
          }
          final order = matches.first;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      order.id,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  StatusPill(status: order.status),
                ],
              ),
              const SizedBox(height: 4),
              Text('${order.carrier}  ·  ${order.estimatedDelivery}'),
              const SizedBox(height: 12),
              _RouteCard(order: order),
            ],
          );
        },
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

