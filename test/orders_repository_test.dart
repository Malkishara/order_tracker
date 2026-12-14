import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:order_tracker/features/orders/bloc/orders_bloc.dart';
import 'package:order_tracker/features/orders/data/order.dart';
import 'package:order_tracker/features/orders/data/order_export_service.dart';
import 'package:order_tracker/features/orders/data/order_excel_exporter.dart';
import 'package:order_tracker/features/orders/data/orders_repository.dart';

void main() {
  test(
    'in-memory repository provides eight orders and persists remarks',
    () async {
      final repository = InMemoryOrdersRepository();
      final orders = await repository.fetchOrders();

      expect(orders, hasLength(8));
      expect(
        orders.map((order) => order.status).toSet(),
        containsAll(OrderStatus.values),
      );
      expect(orders.every((order) => order.amount > 0), isTrue);
      expect(orders.every((order) => order.routePoints.isNotEmpty), isTrue);
      expect(orders.every((order) => order.currentPosition != null), isTrue);

      await repository.addRemark(
        orderId: orders.first.id,
        remark: 'Call before delivery.',
      );

      final updatedOrders = await repository.fetchOrders();
      expect(updatedOrders.first.remarks, contains('Call before delivery.'));
    },
  );

  test('bloc reports loading results and remark updates', () async {
    final bloc = OrdersBloc(InMemoryOrdersRepository());
    bloc.add(OrdersRequested());

    final loaded = await bloc.stream.firstWhere(
      (state) => state.status == OrdersStatus.loaded,
    );
    expect(loaded.orders, hasLength(8));

    bloc.add(
      OrderRemarkAdded(
        orderId: loaded.orders.first.id,
        remark: 'Leave at reception.',
      ),
    );
    final updated = await bloc.stream.firstWhere(
      (state) =>
          state.status == OrdersStatus.loaded &&
          state.orders.first.remarks.contains('Leave at reception.'),
    );
    expect(updated.orders.first.remarks, contains('Leave at reception.'));
    await bloc.close();
  });

  test('bloc exposes repository errors and empty results', () async {
    final failingBloc = OrdersBloc(_FailingOrdersRepository());
    failingBloc.add(OrdersRequested());
    final failure = await failingBloc.stream.firstWhere(
      (state) => state.status == OrdersStatus.failure,
    );
    expect(failure.errorMessage, contains('Unable to load orders'));
    await failingBloc.close();

    final emptyBloc = OrdersBloc(_EmptyOrdersRepository());
    emptyBloc.add(OrdersRequested());
    final empty = await emptyBloc.stream.firstWhere(
      (state) => state.status == OrdersStatus.loaded,
    );
    expect(empty.orders, isEmpty);
    await emptyBloc.close();
  });

  test('bloc sends loaded orders to the export service', () async {
    final exportService = _RecordingExportService();
    final repository = InMemoryOrdersRepository();
    final bloc = OrdersBloc(repository, exportService: exportService);
    bloc.add(OrdersRequested());
    await bloc.stream.firstWhere(
      (state) => state.status == OrdersStatus.loaded,
    );

    bloc.add(OrdersExportRequested());
    final exported = await bloc.stream.firstWhere(
      (state) => state.exportStatus == OrderExportStatus.complete,
    );

    expect(exportService.fileName, OrderExcelExporter.fileName);
    expect(exportService.bytes, isNotNull);
    expect(exportService.bytes!.isNotEmpty, isTrue);
    expect(repository.savedExports[OrderExcelExporter.fileName], isNotEmpty);
    expect(exported.exportStatus, OrderExportStatus.complete);
    await bloc.close();
  });
}

class _FailingOrdersRepository implements OrdersRepository {
  @override
  Stream<List<Order>> watchOrders() => Stream.error(StateError('offline'));

  @override
  Future<void> addRemark({required String orderId, required String remark}) {
    throw UnimplementedError();
  }

  @override
  Future<List<Order>> fetchOrders() async {
    throw StateError('offline');
  }

  @override
  Future<void> saveExport({
    required String fileName,
    required List<int> bytes,
  }) async {}
}

class _EmptyOrdersRepository implements OrdersRepository {
  @override
  Stream<List<Order>> watchOrders() => Stream.value([]);

  @override
  Future<void> addRemark({required String orderId, required String remark}) {
    throw UnimplementedError();
  }

  @override
  Future<List<Order>> fetchOrders() async => [];

  @override
  Future<void> saveExport({
    required String fileName,
    required List<int> bytes,
  }) async {}
}

class _RecordingExportService implements OrderExportService {
  Uint8List? bytes;
  String? fileName;

  @override
  Future<void> share(Uint8List bytes, {required String fileName}) async {
    this.bytes = bytes;
    this.fileName = fileName;
  }
}
