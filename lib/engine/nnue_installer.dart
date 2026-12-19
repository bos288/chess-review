/// Copies the bundled NNUE network out of the app's assets once.
///
/// Stockfish needs a real file path, and assets live inside the app package,
/// so on first launch (and after an update that changes the network) the
/// network is written to the app support directory. Other `.nnue` files there
/// are deleted.
library;

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'engine_config.dart';

/// Returns the path of the installed network, copying it first if needed.
Future<String> installNnue({AssetBundle? bundle}) async {
  final dir = await getApplicationSupportDirectory();
  final target = File(p.join(dir.path, nnueName));

  // The network's name is its checksum, and it only ever appears under that
  // name after a complete write (see the rename below), so existing is enough.
  if (target.existsSync()) return target.path;

  // Loads the whole ~98 MB asset into memory once; only on first launch.
  final data = await (bundle ?? rootBundle).load(nnueAssetPath);
  for (final f in dir.listSync().whereType<File>()) {
    if (f.path.endsWith('.nnue') || f.path.endsWith('.nnue.part')) {
      f.deleteSync();
    }
  }
  // Write to a temporary name first, so a crash mid-copy never leaves a
  // truncated network behind under the real name.
  final tmp = File('${target.path}.part');
  await tmp.writeAsBytes(
    data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    flush: true,
  );
  await tmp.rename(target.path);
  return target.path;
}
