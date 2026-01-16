import 'dart:io';

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

class FileStorage {
  Future<String> copyToAppStorage(File source, {String folder = 'media'}) async {
    final directory = await getApplicationDocumentsDirectory();
    final targetDir = Directory(join(directory.path, folder));
    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }
    final fileName = basename(source.path);
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final newPath = join(targetDir.path, '${timestamp}_$fileName');
    final copiedFile = await source.copy(newPath);
    return copiedFile.path;
  }
}
