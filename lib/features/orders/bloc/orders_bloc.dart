import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/order.dart';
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

class OrdersExportRequested extends OrdersEvent {}

class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  OrdersBloc(this._repository, {OrderExportService? exportService})
    : _exportService = exportService ?? SharePlusOrderExportService(),
      super(const OrdersState()) {
    on<OrdersRequested>(_onOrdersRequested);
    on<OrderRemarkAdded>(_onOrderRemarkAdded);
    on<OrdersExportRequested>(_onOrdersExportRequested);
  }

  final OrdersRepository _repository;
  final OrderExportService _exportService;

  Future<void> _onOrdersRequested(
    OrdersRequested event,
    Emitter<OrdersState> emit,
  ) async {
    emit(const OrdersState(status: OrdersStatus.loading));
    try {
      final orders = await _repository.fetchOrders();
      emit(OrdersState(status: OrdersStatus.loaded, orders: orders));
    } catch (error) {
      emit(
        OrdersState(
          status: OrdersStatus.failure,
          errorMessage: 'Unable to load orders: $error',
        ),
      );
    }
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
      await _exportService.export(orders);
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
