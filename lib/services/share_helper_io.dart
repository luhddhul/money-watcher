import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

bool get canShareFiles => Platform.isAndroid || Platform.isIOS;

Future<bool> shareBackupFile(String fileName, List<int> bytes) async {
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/$fileName');
  await file.writeAsBytes(bytes);
  final result = await SharePlus.instance.share(
    ShareParams(
      files: [XFile(file.path, mimeType: 'application/json')],
      title: fileName,
    ),
  );
  return result.status == ShareResultStatus.success;
}
