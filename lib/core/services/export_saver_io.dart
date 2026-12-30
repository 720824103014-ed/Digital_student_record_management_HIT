import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

const String _xlsxMimeType =
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

/// Saves the `.xlsx` file to local device storage and triggers a platform share dialog.
Future<String?> saveAndShareExcelBytes({
  required Uint8List bytes,
  required String fileName,
}) async {
  Directory targetDir;
  try {
    targetDir =
        await getDownloadsDirectory() ??
        await getApplicationDocumentsDirectory();
  } catch (_) {
    targetDir = Directory.systemTemp;
  }

  final file = File('${targetDir.path}${Platform.pathSeparator}$fileName');
  await file.writeAsBytes(bytes, flush: true);

  try {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: _xlsxMimeType, name: fileName)],
        subject: fileName,
        text: 'Smart Student Hub Exported Report ($fileName)',
      ),
    );
  } catch (_) {
    // Headless or test environments may not support native share dialogs.
  }

  return file.path;
}
