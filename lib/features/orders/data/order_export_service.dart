import 'dart:typed_data';

import 'package:share_plus/share_plus.dart';

import 'order.dart';
import 'order_excel_exporter.dart';

abstract interface class OrderExportService {
  Future<void> export(List<Order> orders);
}

typedef ShareExcelFile = Future<void> Function(
  Uint8List bytes,
  String fileName,
);

class SharePlusOrderExportService implements OrderExportService {
  SharePlusOrderExportService({OrderExcelExporter? exporter, this.shareFile})
    : _exporter = exporter ?? OrderExcelExporter();

  static const fileName = 'orders_export.xlsx';
  static const _mimeType =
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

  final OrderExcelExporter _exporter;
  final ShareExcelFile? shareFile;

  @override
  Future<void> export(List<Order> orders) async {
    if (orders.isEmpty) {
      throw StateError('There are no orders to export.');
    }

    final bytes = _exporter.createWorkbook(orders);
    final share = shareFile;
    if (share != null) {
      await share(bytes, fileName);
      return;
    }

    final file = XFile.fromData(bytes, mimeType: _mimeType, name: fileName);
    await SharePlus.instance.share(
      ShareParams(
        files: [file],
        fileNameOverrides: [fileName],
        title: 'Download Excel',
        subject: 'Order Tracker orders',
        downloadFallbackEnabled: true,
      ),
    );
  }
}
