import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Android's side of `flutter_secure_storage`, as its 11.2.0 behaves when the
/// key store refuses to open a storage: with `resetOnError` it erases all of
/// it and goes on, without it every call fails, even to delete.
class FakeKeyStore {
  FakeKeyStore() {
    const channel = MethodChannel(
      'plugins.it_nomads.com/flutter_secure_storage',
    );
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          ..setMockMethodCallHandler(channel, _answer);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  }

  /// What is saved in the storage with everything.
  final Map<String, String> main = {};

  /// What is saved in the others, by their names.
  final Map<String, Map<String, String>> others = {};

  /// How many of the next calls to [main] fail.
  int failures = 0;

  /// [main] never opens; [allBroken], nor do the others.
  bool isBroken = false;
  bool allBroken = false;

  Future<Object?> _answer(MethodCall call) async {
    final arguments = call.arguments as Map;
    final options = arguments['options'] as Map;
    final key = arguments['key'] as String;
    final name = options['storageNamespace'] as String;
    final saved = name.isEmpty ? main : others.putIfAbsent(name, () => {});
    final fails = name.isEmpty && (isBroken || failures > 0);
    if (fails && failures > 0) failures--;
    if (fails || allBroken) {
      if (options['resetOnError'] != 'true' || allBroken) {
        throw PlatformException(code: 'Exception encountered');
      }
      saved.clear();
    }
    switch (call.method) {
      case 'read':
        return saved[key];
      case 'write':
        saved[key] = arguments['value'] as String;
      case 'delete':
        saved.remove(key);
    }
    return null;
  }
}
