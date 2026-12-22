import 'package:anix/domain/models/app_update.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final valid = {
    'versionCode': 3,
    'versionName': '1.0.2',
    'apkUrl': 'https://github.com/o/r/releases/download/v1.0.2/anix.apk',
    'sha256': 'f' * 64,
    'sizeBytes': 21000000,
    'notes': {'en': ' News ', 'pt': 'Novidades', 'es': ''},
  };

  test('parses the published manifest', () {
    final update = AppUpdate.fromJson(valid)!;
    expect(update.versionCode, 3);
    expect(update.versionName, '1.0.2');
    expect(update.sizeBytes, 21000000);
    expect(update.notes, {'en': 'News', 'pt': 'Novidades'});
    expect(update.notesFor('pt'), 'Novidades');
    expect(update.notesFor('es'), 'News');
    expect(update.notesFor('ja'), 'News');
  });

  test('rejects manifests it could not install safely', () {
    expect(AppUpdate.fromJson(null), isNull);
    expect(AppUpdate.fromJson({...valid, 'versionCode': '3'}), isNull);
    expect(AppUpdate.fromJson({...valid, 'sha256': 'abc'}), isNull);
    expect(
      AppUpdate.fromJson({...valid, 'apkUrl': 'http://insecure/anix.apk'}),
      isNull,
    );
  });

  test('missing optional fields get defaults', () {
    final update = AppUpdate.fromJson({...valid}..remove('notes'))!;
    expect(update.notes, isEmpty);
    expect(update.notesFor('pt'), isEmpty);
  });

  test('plain-string notes count as English', () {
    final update = AppUpdate.fromJson({...valid, 'notes': 'Fixes'})!;
    expect(update.notesFor('pt'), 'Fixes');
  });
}
