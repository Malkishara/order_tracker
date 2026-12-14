import 'dart:typed_data';

import 'package:excel/excel.dart';

import 'order.dart';

class OrderExcelExporter {
  static const fileName = 'orders_export.xlsx';

  Uint8List createWorkbook(List<Order> orders) {
    final workbook = Excel.createExcel();
    workbook.rename('Sheet1', 'Orders');
    final sheet = workbook['Orders'];

    sheet.appendRow([
      TextCellValue('Order ID'),
      TextCellValue('Customer'),
      TextCellValue('Destination'),
      TextCellValue('Status'),
      TextCellValue('Amount (LKR)'),
      TextCellValue('Paid'),
      TextCellValue('Carrier'),
      TextCellValue('Estimated Delivery'),
      TextCellValue('Remarks'),
      TextCellValue('Route'),
      TextCellValue('Delivery Charge (LKR)'),
    ]);

    for (final order in orders) {
      sheet.appendRow([
        TextCellValue(order.id),
        TextCellValue(order.customerName),
        TextCellValue(order.destination),
        TextCellValue(order.statusLabel),
        DoubleCellValue(order.amount),
        BoolCellValue(order.paid),
        TextCellValue(order.carrier),
        TextCellValue(order.estimatedDelivery),
        TextCellValue(order.remarks.join(' | ')),
        TextCellValue(
          order.routePoints.map((point) => point.location).join(' -> '),
        ),
        DoubleCellValue(order.deliveryCharge),
      ]);
    }

    final bytes = workbook.encode();
    if (bytes == null) {
      throw StateError('Unable to generate the orders spreadsheet.');
    }
    return Uint8List.fromList(bytes);
  }
}
