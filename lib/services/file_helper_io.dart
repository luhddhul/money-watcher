import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

Future<void> downloadBackupFile(String fileName, List<int> bytes) async {
  final result = await FilePicker.platform.saveFile(
    dialogTitle: 'Save Backup',
    fileName: fileName,
    bytes: Uint8List.fromList(bytes),
  );
  if (result != null) {
    final file = File(result);
    await file.writeAsBytes(bytes);
  }
}
