// Downloads the Stockfish NNUE network into assets/nnue/ and checks it.
//
// The network is ~98 MB, so it isn't kept in git. Run this once after
// cloning, and in CI before building:
//
//   dart run tool/fetch_nnue.dart
//
// Stockfish names each network after the first 12 hex digits of its SHA-256,
// so the file's name is also its checksum.
import 'dart:io';

import 'package:crypto/crypto.dart';

// Keep in step with `Stockfish.latestNNUE` in package:multistockfish.
const netName = 'nn-1a298aa575a0.nnue';
const sourceUrl = 'https://tests.stockfishchess.org/api/nn/$netName';

Future<void> main() async {
  final file = File('assets/nnue/$netName');
  if (file.existsSync() && await _isValid(file)) {
    stdout.writeln('$netName already present and valid.');
    return;
  }

  file.parent.createSync(recursive: true);
  final tmp = File('${file.path}.part');
  stdout.writeln('Downloading $sourceUrl ...');
  final client = HttpClient();
  try {
    final request = await client.getUrl(Uri.parse(sourceUrl));
    final response = await request.close();
    if (response.statusCode != 200) {
      stderr.writeln('Download failed: HTTP ${response.statusCode}');
      exitCode = 1;
      return;
    }
    await response.pipe(tmp.openWrite());
  } finally {
    client.close();
  }

  if (!await _isValid(tmp)) {
    tmp.deleteSync();
    stderr.writeln('Checksum mismatch: the downloaded file is not $netName.');
    exitCode = 1;
    return;
  }
  tmp.renameSync(file.path);
  stdout.writeln('Saved ${file.path} (${file.lengthSync()} bytes).');
}

Future<bool> _isValid(File f) async {
  final digest = await sha256.bind(f.openRead()).first;
  final expected = netName.substring(3, 15); // "nn-<12 hex>.nnue"
  return digest.toString().startsWith(expected);
}
