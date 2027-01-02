import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:anix/data/services/json_decoding.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// An edit of a saved answer's `data`. It runs on another isolate, so it may
/// only capture plain values: make it with a top-level function.
typedef SavedResponseEdit =
    Map<String, dynamic> Function(Map<String, dynamic> data);

/// AniList answers kept on the device, exactly as they arrived, so the tabs
/// open with what they last showed while the network answers. They live in the
/// app's cache folder: Android may delete them at any time, and every failure
/// reads as "nothing saved".
class SavedResponseStore {
  SavedResponseStore({Future<Directory> Function()? directory})
    : _root = directory ?? getApplicationCacheDirectory;

  /// Answers of titles or accounts no longer opened are dropped after this.
  static const Duration maxAge = Duration(days: 30);

  final Future<Directory> Function() _root;
  late final Future<Directory> _folder = _root().then(
    (root) => Directory('${root.path}/saved_responses'),
  );

  /// The last change, which the next one waits for.
  Future<void> _lastChange = Future.value();
  bool _pruned = false;

  Future<void> _change(Future<void> Function(Directory folder) action) =>
      _lastChange = _lastChange.then((_) async {
        try {
          await action(await _folder);
        } catch (e) {
          debugPrint('Saved responses: $e');
        }
      });

  static File _fileOf(Directory folder, String key) =>
      File('${folder.path}/${_hash(key)}.json');

  /// FNV-1a, 64 bits: the same on every launch, unlike `hashCode`. The key
  /// holds the session token, which never reaches the disk.
  static String _hash(String key) {
    var hash = 0xcbf29ce484222325;
    for (final byte in utf8.encode(key)) {
      hash = (hash ^ byte) * 0x100000001b3;
    }
    return hash.toUnsigned(64).toRadixString(16);
  }

  /// The `data` of the answer saved under [key], once the changes asked for
  /// before are done.
  Future<Map<String, dynamic>?> read(String key) async {
    await _lastChange;
    try {
      final file = _fileOf(await _folder, key);
      if (!await file.exists()) return null;
      final data = (await decodeJsonObject(await file.readAsBytes()))['data'];
      return data is Map<String, dynamic> ? data : null;
    } catch (e) {
      debugPrint('Saved responses: $e');
      return null;
    }
  }

  /// Saves [body], an AniList answer as it arrived.
  Future<void> write(String key, Uint8List body) => _change((folder) async {
    await folder.create(recursive: true);
    if (!_pruned) {
      _pruned = true;
      await _prune(folder);
    }
    // Through a second file, so a write cut short leaves the old answer.
    final path = _fileOf(folder, key).path;
    await File('$path.tmp').writeAsBytes(body);
    await File('$path.tmp').rename(path);
  });

  static Future<void> _prune(Directory folder) async {
    final oldest = DateTime.now().subtract(maxAge);
    await for (final file in folder.list()) {
      if (file is File && (await file.lastModified()).isBefore(oldest)) {
        await file.delete();
      }
    }
  }

  /// Replaces what is saved under [key] with what [edit] makes of it; nothing
  /// is written when it returns the same object.
  Future<void> update(String key, SavedResponseEdit edit) =>
      _change((folder) async {
        final path = _fileOf(folder, key).path;
        await Isolate.run(() => _edit(path, edit));
      });

  static void _edit(String path, SavedResponseEdit edit) {
    final file = File(path);
    if (!file.existsSync()) return;
    final data = parseJsonObject(file.readAsBytesSync())['data'];
    if (data is! Map<String, dynamic>) return;
    final edited = edit(data);
    if (identical(edited, data)) return;
    File('$path.tmp')
      ..writeAsBytesSync(JsonUtf8Encoder().convert({'data': edited}))
      ..renameSync(path);
  }

  Future<void> clear() => _change((folder) async {
    if (await folder.exists()) await folder.delete(recursive: true);
  });
}
