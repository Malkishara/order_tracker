import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:order_tracker/features/orders/data/order_excel_exporter.dart';
import 'package:order_tracker/features/orders/data/order_export_service.dart';
import 'package:order_tracker/features/orders/data/orders_repository.dart';

void main() {
  test('workbook includes the order details and can be decoded', () async {
    final orders = await InMemoryOrdersRepository().fetchOrders();
    final bytes = OrderExcelExporter().createWorkbook(orders);
    final sheet = Excel.decodeBytes(bytes).tables['Orders']!;
    final rows = sheet.rows;

    expect(Excel.decodeBytes(bytes).tables.keys, ['Orders']);
    expect(rows, hasLength(orders.length + 1));
    expect((rows.first[0]!.value as TextCellValue).value.text, 'Order ID');
    expect((rows[1][0]!.value as TextCellValue).value.text, orders.first.id);
    final amount = rows[1][4]!.value!;
    expect(amount, anyOf(isA<IntCellValue>(), isA<DoubleCellValue>()));
    expect(double.parse(amount.toString()), orders.first.amount);
    expect((rows[1][5]!.value as BoolCellValue).value, orders.first.paid);
    expect(
      (rows[1][8]!.value as TextCellValue).value.text,
      orders.first.remarks.join(' | '),
    );
  });

  test('share service sends the generated workbook and filename', () async {
    final orders = await InMemoryOrdersRepository().fetchOrders();
    final bytes = OrderExcelExporter().createWorkbook(orders);
    String? receivedFileName;
    final service = SharePlusOrderExportService(
      shareFile: (bytes, fileName) async {
        receivedFileName = fileName;
        expect(Excel.decodeBytes(bytes).tables['Orders']!.rows.length, 7);
      },
    );

    await service.share(bytes, fileName: OrderExcelExporter.fileName);

    expect(receivedFileName, OrderExcelExporter.fileName);
  });
}
