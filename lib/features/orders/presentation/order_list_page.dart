import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_message_view.dart';
import '../bloc/orders_bloc.dart';
import '../data/order.dart';
import 'order_card.dart';

/// Orders of one status (or all orders), with Excel download.
class OrderListPage extends StatelessWidget {
  const OrderListPage({this.status, super.key});

  final OrderStatus? status;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OrdersBloc, OrdersState>(
      builder: (context, state) {
        final orders = status == null
            ? state.orders
            : state.orders.where((order) => order.status == status).toList();
        final exporting = state.exportStatus == OrderExportStatus.exporting;

        return Scaffold(
          appBar: AppBar(
            title: Text(status?.label ?? 'All Orders'),
            actions: [
              IconButton(
                tooltip: 'Download Excel',
                onPressed: orders.isEmpty || exporting
                    ? null
                    : () => context.read<OrdersBloc>().add(
                        OrdersExportRequested(orders: orders),
                      ),
                icon: exporting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.download_outlined),
              ),
            ],
          ),
          body: orders.isEmpty
              ? const AppMessageView(
                  icon: Icons.inventory_2_outlined,
                  title: 'No orders',
                  message: 'Orders with this status will appear here.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: orders.length,
                  itemBuilder: (context, index) =>
                      OrderCard(order: orders[index]),
                ),
        );
      },
    );
  }
}
