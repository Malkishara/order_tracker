import 'dart:typed_data';

import 'package:share_plus/share_plus.dart';

abstract interface class OrderExportService {
  Future<void> share(Uint8List bytes, {required String fileName});
}

typedef ShareExcelFile = Future<void> Function(
  Uint8List bytes,
  String fileName,
);

class SharePlusOrderExportService implements OrderExportService {
  SharePlusOrderExportService({this.shareFile});

  static const _mimeType =
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

  final ShareExcelFile? shareFile;

  @override
  Future<void> share(Uint8List bytes, {required String fileName}) async {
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
