enum OrderStatus {
  draft,
  confirmed,
  cancelled,
  delivered,
  partiallyDelivered,
  rescheduled,
  failedToDeliver,
}

enum InvoiceStatus { pending, paid, approved }

extension OrderStatusLabel on OrderStatus {
  String get label => switch (this) {
    OrderStatus.draft => 'Draft',
    OrderStatus.confirmed => 'Confirmed',
    OrderStatus.cancelled => 'Cancelled',
    OrderStatus.delivered => 'Delivered',
    OrderStatus.partiallyDelivered => 'Partially Delivered',
    OrderStatus.rescheduled => 'Rescheduled',
    OrderStatus.failedToDeliver => 'Failed To Deliver',
  };
}

/// Maps status names saved by earlier versions of the app.
const _legacyStatuses = {
  'pending': 'draft',
  'processing': 'confirmed',
  'shipped': 'confirmed',
};

class RoutePoint {
  const RoutePoint({
    required this.location,
    required this.latitude,
    required this.longitude,
  });

  final String location;
  final double latitude;
  final double longitude;

  Map<String, Object> toMap() => {
    'location': location,
    'latitude': latitude,
    'longitude': longitude,
  };

  factory RoutePoint.fromMap(Map<String, dynamic> map) {
    final location = map['location'];
    final latitude = map['latitude'];
    final longitude = map['longitude'];
    if (location is! String || latitude is! num || longitude is! num) {
      throw const FormatException('Invalid route point data.');
    }

    return RoutePoint(
      location: location,
      latitude: latitude.toDouble(),
      longitude: longitude.toDouble(),
    );
  }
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
    required this.invoiceStatus,
    required this.deliveryCharge,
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
  final InvoiceStatus invoiceStatus;
  final double deliveryCharge;
  final List<String> remarks;
  final List<RoutePoint> routePoints;
  final RoutePoint? currentPosition;

  RoutePoint? get warehouse => routePoints.isEmpty ? null : routePoints.first;

  RoutePoint? get destinationPoint =>
      routePoints.isEmpty ? null : routePoints.last;

  bool get paid => invoiceStatus != InvoiceStatus.pending;

  String get statusLabel => status.label;

  Map<String, Object?> toMap() => {
    'customerName': customerName,
    'destination': destination,
    'carrier': carrier,
    'status': status.name,
    'estimatedDelivery': estimatedDelivery,
    'amount': amount,
    'invoiceStatus': invoiceStatus.name,
    'deliveryCharge': deliveryCharge,
    'remarks': remarks,
    'routePoints': routePoints.map((point) => point.toMap()).toList(),
    'currentPosition': currentPosition?.toMap(),
  };

  factory Order.fromMap(String id, Map<String, dynamic> map) {
    final rawStatus = map['status'];
    final statusName = _legacyStatuses[rawStatus] ?? rawStatus;
    final status = OrderStatus.values.where(
      (candidate) => candidate.name == statusName,
    );
    if (statusName is! String || status.isEmpty) {
      throw FormatException('Order $id has an invalid status.');
    }

    final customerName = map['customerName'];
    final destination = map['destination'];
    final carrier = map['carrier'];
    final estimatedDelivery = map['estimatedDelivery'];
    final amount = map['amount'];
    final invoiceName =
        map['invoiceStatus'] ?? (map['paid'] == true ? 'paid' : 'pending');
    final invoice = InvoiceStatus.values.where(
      (candidate) => candidate.name == invoiceName,
    );
    final deliveryCharge = map['deliveryCharge'] ?? 0;
    final rawRemarks = map['remarks'];
    final rawRoutePoints = map['routePoints'];
    if (customerName is! String ||
        destination is! String ||
        carrier is! String ||
        estimatedDelivery is! String ||
        amount is! num ||
        invoice.isEmpty ||
        deliveryCharge is! num ||
        rawRemarks is! List ||
        rawRoutePoints is! List) {
      throw FormatException('Order $id has invalid field data.');
    }

    final remarks = rawRemarks
        .map((remark) {
          if (remark is! String) {
            throw FormatException('Order $id has an invalid remark.');
          }
          return remark;
        })
        .toList(growable: false);
    final routePoints = rawRoutePoints
        .map((point) {
          if (point is! Map) {
            throw FormatException('Order $id has an invalid route point.');
          }
          return RoutePoint.fromMap(Map<String, dynamic>.from(point));
        })
        .toList(growable: false);
    final rawCurrentPosition = map['currentPosition'];
    final currentPosition = rawCurrentPosition == null
        ? null
        : rawCurrentPosition is Map
        ? RoutePoint.fromMap(Map<String, dynamic>.from(rawCurrentPosition))
        : throw FormatException('Order $id has an invalid current position.');

    return Order(
      id: id,
      customerName: customerName,
      destination: destination,
      carrier: carrier,
      status: status.first,
      estimatedDelivery: estimatedDelivery,
      amount: amount.toDouble(),
      invoiceStatus: invoice.first,
      deliveryCharge: deliveryCharge.toDouble(),
      remarks: remarks,
      routePoints: routePoints,
      currentPosition: currentPosition,
    );
  }

  Order copyWith({List<String>? remarks}) {
    return Order(
      id: id,
      customerName: customerName,
      destination: destination,
      carrier: carrier,
      status: status,
      estimatedDelivery: estimatedDelivery,
      amount: amount,
      invoiceStatus: invoiceStatus,
      deliveryCharge: deliveryCharge,
      remarks: remarks ?? this.remarks,
      routePoints: routePoints,
      currentPosition: currentPosition,
    );
  }
}
