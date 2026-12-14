import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/order.dart';
import '../data/order_excel_exporter.dart';
import '../data/order_export_service.dart';
import '../data/orders_repository.dart';

enum OrdersStatus { initial, loading, loaded, failure }

enum OrderExportStatus { initial, exporting, complete, failure }

class OrdersState {
  const OrdersState({
    this.status = OrdersStatus.initial,
    this.orders = const [],
    this.errorMessage,
    this.exportStatus = OrderExportStatus.initial,
    this.exportError,
  });

  final OrdersStatus status;
  final List<Order> orders;
  final String? errorMessage;
  final OrderExportStatus exportStatus;
  final String? exportError;
}

sealed class OrdersEvent {}

class OrdersRequested extends OrdersEvent {}

class OrderRemarkAdded extends OrdersEvent {
  OrderRemarkAdded({required this.orderId, required this.remark});

  final String orderId;
  final String remark;
}

class OrdersExportRequested extends OrdersEvent {
  OrdersExportRequested({this.orders});

  /// Orders to export. All loaded orders are exported when this is null.
  final List<Order>? orders;
}

class _OrdersSnapshotReceived extends OrdersEvent {
  _OrdersSnapshotReceived(this.orders);

  final List<Order> orders;
}

class _OrdersWatchFailed extends OrdersEvent {
  _OrdersWatchFailed(this.errorMessage);

  final String errorMessage;
}

class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  OrdersBloc(
    this._repository, {
    OrderExportService? exportService,
    OrderExcelExporter? excelExporter,
  }) : _exportService = exportService ?? SharePlusOrderExportService(),
       _excelExporter = excelExporter ?? OrderExcelExporter(),
       super(const OrdersState()) {
    on<OrdersRequested>(_onOrdersRequested);
    on<OrderRemarkAdded>(_onOrderRemarkAdded);
    on<OrdersExportRequested>(_onOrdersExportRequested);
    on<_OrdersSnapshotReceived>((event, emit) {
      emit(OrdersState(status: OrdersStatus.loaded, orders: event.orders));
    });
    on<_OrdersWatchFailed>((event, emit) {
      emit(
        OrdersState(
          status: OrdersStatus.failure,
          errorMessage: event.errorMessage,
        ),
      );
    });
  }

  final OrdersRepository _repository;
  final OrderExportService _exportService;
  final OrderExcelExporter _excelExporter;
  StreamSubscription<List<Order>>? _ordersSubscription;

  Future<void> _onOrdersRequested(
    OrdersRequested event,
    Emitter<OrdersState> emit,
  ) async {
    emit(const OrdersState(status: OrdersStatus.loading));
    await _ordersSubscription?.cancel();
    try {
      _ordersSubscription = _repository.watchOrders().listen(
        (orders) {
          if (!isClosed) add(_OrdersSnapshotReceived(orders));
        },
        onError: (Object error) {
          if (!isClosed) {
            add(_OrdersWatchFailed('Unable to load orders: $error'));
          }
        },
      );
    } catch (error) {
      emit(
        OrdersState(
          status: OrdersStatus.failure,
          errorMessage: 'Unable to load orders: $error',
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _ordersSubscription?.cancel();
    await super.close();
  }

  Future<void> _onOrderRemarkAdded(
    OrderRemarkAdded event,
    Emitter<OrdersState> emit,
  ) async {
    try {
      await _repository.addRemark(orderId: event.orderId, remark: event.remark);
      final orders = await _repository.fetchOrders();
      emit(OrdersState(status: OrdersStatus.loaded, orders: orders));
    } catch (error) {
      emit(
        OrdersState(
          status: OrdersStatus.failure,
          orders: state.orders,
          errorMessage: 'Unable to add remark: $error',
        ),
      );
    }
  }

  Future<void> _onOrdersExportRequested(
    OrdersExportRequested event,
    Emitter<OrdersState> emit,
  ) async {
    final currentStatus = state.status;
    final orders = state.orders;
    emit(
      OrdersState(
        status: currentStatus,
        orders: orders,
        exportStatus: OrderExportStatus.exporting,
      ),
    );
    try {
      final selected = event.orders ?? orders;
      if (selected.isEmpty) {
        throw StateError('There are no orders to export.');
      }
      final bytes = _excelExporter.createWorkbook(selected);
      await _repository.saveExport(
        fileName: OrderExcelExporter.fileName,
        bytes: bytes,
      );
      await _exportService.share(bytes, fileName: OrderExcelExporter.fileName);
      emit(
        OrdersState(
          status: currentStatus,
          orders: orders,
          exportStatus: OrderExportStatus.complete,
        ),
      );
    } catch (error) {
      emit(
        OrdersState(
          status: currentStatus,
          orders: orders,
          exportStatus: OrderExportStatus.failure,
          exportError: 'Unable to export orders: $error',
        ),
      );
    }
  }
}
