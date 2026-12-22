import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

/// Above this, parsing takes long enough to drop frames on a modest phone.
const int _heavyBytes = 200 * 1024;

/// Straight from the bytes: about three times faster than building the whole
/// text first.
final _decoder = utf8.decoder.fuse(json.decoder);

/// The JSON object in [bytes], parsed off the main isolate when it is big (a
/// whole anime list). Throws [FormatException] when they hold anything else.
Future<Map<String, dynamic>> decodeJsonObject(Uint8List bytes) async =>
    bytes.length < _heavyBytes
    ? parseJsonObject(bytes)
    : await Isolate.run(() => parseJsonObject(bytes));

/// [decodeJsonObject] on the current isolate.
Map<String, dynamic> parseJsonObject(Uint8List bytes) {
  final decoded = _decoder.convert(bytes);
  if (decoded is Map<String, dynamic>) return decoded;
  throw const FormatException('Not a JSON object');
}
