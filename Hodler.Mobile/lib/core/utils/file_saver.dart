import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import 'file_downloader.dart';

/// Saves [bytes] using a browser download when available, otherwise the native
/// save-file dialog.
///
/// Returns `true` when the file was saved, `false` when saving failed, and
/// `null` when the user cancelled the save dialog.
Future<bool?> saveFileBytes({
  required Uint8List bytes,
  required String fileName,
  String? dialogTitle,
}) async {
  try {
    downloadFile(bytes, fileName);
    return true;
  } catch (_) {
    try {
      final outputFile = await FilePicker.platform.saveFile(
        dialogTitle: dialogTitle,
        fileName: fileName,
        bytes: bytes,
      );
      if (outputFile == null) return null;
      return true;
    } catch (_) {
      return false;
    }
  }
}
