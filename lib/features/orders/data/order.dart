enum OrderStatus { pending, processing, shipped, delivered, cancelled }

extension OrderStatusLabel on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.processing:
        return 'Processing';
      case OrderStatus.shipped:
        return 'Shipped';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }
}

class RoutePoint {
  const RoutePoint({
    required this.location,
    required this.latitude,
    required this.longitude,
  });

  final String location;
  final double latitude;
  final double longitude;
}

class Order {
  const Order({
    required this.id,
    required this.customerName,
    required this.destination,
    required this.carrier,
    required this.status,
    required this.estimatedDelivery,
    required this.amount,
    required this.paid,
    required this.remarks,
    required this.routePoints,
    required this.currentPosition,
  });

  final String id;
  final String customerName;
  final String destination;
  final String carrier;
  final OrderStatus status;
  final String estimatedDelivery;
  final double amount;
  final bool paid;
  final List<String> remarks;
  final List<RoutePoint> routePoints;
  final RoutePoint? currentPosition;

  RoutePoint? get warehouse => routePoints.isEmpty ? null : routePoints.first;

  RoutePoint? get destinationPoint =>
      routePoints.isEmpty ? null : routePoints.last;

  String get statusLabel => status.label;

  Order copyWith({List<String>? remarks}) {
    return Order(
      id: id,
      customerName: customerName,
      destination: destination,
      carrier: carrier,
      status: status,
      estimatedDelivery: estimatedDelivery,
      amount: amount,
      paid: paid,
      remarks: remarks ?? this.remarks,
      routePoints: routePoints,
      currentPosition: currentPosition,
    );
  }
}
