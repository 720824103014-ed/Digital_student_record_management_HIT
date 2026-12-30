import 'dart:typed_data';

import 'package:share_plus/share_plus.dart';

const String _xlsxMimeType =
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

/// Shares/downloads `.xlsx` bytes directly on Web or non-IO platforms.
Future<String?> saveAndShareExcelBytes({
  required Uint8List bytes,
  required String fileName,
}) async {
  try {
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(bytes, mimeType: _xlsxMimeType, name: fileName),
        ],
        subject: fileName,
        text: 'Smart Student Hub Exported Report ($fileName)',
      ),
    );
  } catch (_) {
    // Ignore if share dialog cannot be presented.
  }
  return fileName;
}
