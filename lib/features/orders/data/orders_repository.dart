import 'order.dart';

abstract interface class OrdersRepository {
  Stream<List<Order>> watchOrders();

  Future<List<Order>> fetchOrders();

  Future<void> addRemark({required String orderId, required String remark});

  Future<void> saveExport({required String fileName, required List<int> bytes});
}

class InMemoryOrdersRepository implements OrdersRepository {
  InMemoryOrdersRepository() : _orders = [...sampleOrders];

  static const sampleOrders = <Order>[
    Order(
      id: 'ORD-LK-2401',
      customerName: 'Nimal Perera',
      destination: 'Colombo 05',
      carrier: 'LankaPost Express',
      status: OrderStatus.draft,
      estimatedDelivery: 'Dec 18',
      amount: 18500,
      invoiceStatus: InvoiceStatus.approved,
      deliveryCharge: 350,
      remarks: ['Customer requested careful handling.'],
      routePoints: [
        RoutePoint(
          location: 'Kandy warehouse',
          latitude: 7.2906,
          longitude: 80.6337,
        ),
        RoutePoint(
          location: 'Colombo sorting centre',
          latitude: 6.9271,
          longitude: 79.8612,
        ),
        RoutePoint(
          location: 'Colombo 05',
          latitude: 6.8897,
          longitude: 79.8684,
        ),
      ],
      currentPosition: RoutePoint(
        location: 'Kandy warehouse',
        latitude: 7.2906,
        longitude: 80.6337,
      ),
    ),
    Order(
      id: 'ORD-LK-2402',
      customerName: 'Amaya Fernando',
      destination: 'Galle Fort',
      carrier: 'Koombiyo Delivery',
      status: OrderStatus.confirmed,
      estimatedDelivery: 'Dec 17',
      amount: 24750,
      invoiceStatus: InvoiceStatus.pending,
      deliveryCharge: 400,
      remarks: [],
      routePoints: [
        RoutePoint(
          location: 'Colombo warehouse',
          latitude: 6.9271,
          longitude: 79.8612,
        ),
        RoutePoint(
          location: 'Galle depot',
          latitude: 6.0535,
          longitude: 80.221,
        ),
        RoutePoint(location: 'Galle Fort', latitude: 6.0269, longitude: 80.217),
      ],
      currentPosition: RoutePoint(
        location: 'Colombo warehouse',
        latitude: 6.9271,
        longitude: 79.8612,
      ),
    ),
    Order(
      id: 'ORD-LK-2403',
      customerName: 'Kavindu Silva',
      destination: 'Kandy City',
      carrier: 'Domex',
      status: OrderStatus.confirmed,
      estimatedDelivery: 'Dec 15',
      amount: 12900,
      invoiceStatus: InvoiceStatus.paid,
      deliveryCharge: 450,
      remarks: ['Dispatched from Colombo this morning.'],
      routePoints: [
        RoutePoint(
          location: 'Colombo hub',
          latitude: 6.9271,
          longitude: 79.8612,
        ),
        RoutePoint(location: 'Kadawatha', latitude: 7.0012, longitude: 79.9519),
        RoutePoint(
          location: 'Kandy City',
          latitude: 7.2906,
          longitude: 80.6337,
        ),
      ],
      currentPosition: RoutePoint(
        location: 'Kadawatha checkpoint',
        latitude: 7.0012,
        longitude: 79.9519,
      ),
    ),
    Order(
      id: 'ORD-LK-2404',
      customerName: 'Sajani Jayawardena',
      destination: 'Jaffna',
      carrier: 'LankaPost Express',
      status: OrderStatus.delivered,
      estimatedDelivery: 'Delivered Dec 12',
      amount: 36900,
      invoiceStatus: InvoiceStatus.approved,
      deliveryCharge: 900,
      remarks: ['Delivered to recipient at the front desk.'],
      routePoints: [
        RoutePoint(
          location: 'Colombo hub',
          latitude: 6.9271,
          longitude: 79.8612,
        ),
        RoutePoint(location: 'Vavuniya', latitude: 8.7514, longitude: 80.4971),
        RoutePoint(location: 'Jaffna', latitude: 9.6615, longitude: 80.0255),
      ],
      currentPosition: RoutePoint(
        location: 'Jaffna',
        latitude: 9.6615,
        longitude: 80.0255,
      ),
    ),
    Order(
      id: 'ORD-LK-2405',
      customerName: 'Tharindu Peris',
      destination: 'Negombo',
      carrier: 'Koombiyo Delivery',
      status: OrderStatus.cancelled,
      estimatedDelivery: 'Cancelled Dec 13',
      amount: 9800,
      invoiceStatus: InvoiceStatus.pending,
      deliveryCharge: 300,
      remarks: ['Cancelled at customer request.'],
      routePoints: [
        RoutePoint(
          location: 'Colombo warehouse',
          latitude: 6.9271,
          longitude: 79.8612,
        ),
        RoutePoint(location: 'Negombo', latitude: 7.2083, longitude: 79.8358),
      ],
      currentPosition: RoutePoint(
        location: 'Colombo warehouse',
        latitude: 6.9271,
        longitude: 79.8612,
      ),
    ),
    Order(
      id: 'ORD-LK-2406',
      customerName: 'Ishara Wijesinghe',
      destination: 'Matara',
      carrier: 'Domex',
      status: OrderStatus.partiallyDelivered,
      estimatedDelivery: 'Dec 19',
      amount: 15750,
      invoiceStatus: InvoiceStatus.pending,
      deliveryCharge: 550,
      remarks: [],
      routePoints: [
        RoutePoint(
          location: 'Colombo warehouse',
          latitude: 6.9271,
          longitude: 79.8612,
        ),
        RoutePoint(
          location: 'Galle depot',
          latitude: 6.0535,
          longitude: 80.221,
        ),
        RoutePoint(location: 'Matara', latitude: 5.9549, longitude: 80.555),
      ],
      currentPosition: RoutePoint(
        location: 'Colombo warehouse',
        latitude: 6.9271,
        longitude: 79.8612,
      ),
    ),
    Order(
      id: 'ORD-LK-2407',
      customerName: 'Dilani Wickrama',
      destination: 'Galle Fort',
      carrier: 'Koombiyo Delivery',
      status: OrderStatus.rescheduled,
      estimatedDelivery: 'Dec 20',
      amount: 24750,
      invoiceStatus: InvoiceStatus.paid,
      deliveryCharge: 400,
      remarks: [],
      routePoints: [
        RoutePoint(
          location: 'Colombo warehouse',
          latitude: 6.9271,
          longitude: 79.8612,
        ),
        RoutePoint(
          location: 'Galle depot',
          latitude: 6.0535,
          longitude: 80.221,
        ),
        RoutePoint(location: 'Galle Fort', latitude: 6.0269, longitude: 80.217),
      ],
      currentPosition: RoutePoint(
        location: 'Colombo warehouse',
        latitude: 6.9271,
        longitude: 79.8612,
      ),
    ),
    Order(
      id: 'ORD-LK-2408',
      customerName: 'Ruwan Bandara',
      destination: 'Kandy City',
      carrier: 'Domex',
      status: OrderStatus.failedToDeliver,
      estimatedDelivery: 'Attempted Dec 12',
      amount: 12900,
      invoiceStatus: InvoiceStatus.pending,
      deliveryCharge: 450,
      remarks: [],
      routePoints: [
        RoutePoint(
          location: 'Colombo hub',
          latitude: 6.9271,
          longitude: 79.8612,
        ),
        RoutePoint(location: 'Kadawatha', latitude: 7.0012, longitude: 79.9519),
        RoutePoint(
          location: 'Kandy City',
          latitude: 7.2906,
          longitude: 80.6337,
        ),
      ],
      currentPosition: RoutePoint(
        location: 'Kadawatha checkpoint',
        latitude: 7.0012,
        longitude: 79.9519,
      ),
    ),
  ];

  final List<Order> _orders;
  final Map<String, List<int>> savedExports = {};

  @override
  Stream<List<Order>> watchOrders() async* {
    yield await fetchOrders();
  }

  @override
  Future<List<Order>> fetchOrders() async => List.unmodifiable(_orders);

  @override
  Future<void> saveExport({
    required String fileName,
    required List<int> bytes,
  }) async {
    savedExports[fileName] = List.unmodifiable(bytes);
  }

  @override
  Future<void> addRemark({
    required String orderId,
    required String remark,
  }) async {
    final text = remark.trim();
    if (text.isEmpty) {
      throw ArgumentError.value(remark, 'remark', 'Remark cannot be empty.');
    }

    final index = _orders.indexWhere((order) => order.id == orderId);
    if (index == -1) {
      throw StateError('Order $orderId was not found.');
    }

    final order = _orders[index];
    _orders[index] = order.copyWith(remarks: [...order.remarks, text]);
  }
}
