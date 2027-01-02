import 'package:anix/data/services/app_update_service.dart';
import 'package:anix/domain/models/app_update.dart';

/// In-memory update source: no channel, network or preferences.
class FakeAppUpdateService extends AppUpdateService {
  InstalledVersion? installed = const InstalledVersion(
    versionCode: 1,
    versionName: '1.0.0',
  );

  /// What is published; null while it can't be read.
  AppUpdate? latest;
  ({int versionCode, DateTime at})? postponedValue;
  AppUpdateException? installError;
  final installed$ = <AppUpdate>[];
  int fetches = 0;

  @override
  Future<InstalledVersion?> installedVersion() async => installed;
  @override
  Future<AppUpdate> fetchLatest() async {
    fetches++;
    return latest ??
        (throw const AppUpdateException(AppUpdateErrorCode.offline));
  }

  @override
  Future<void> downloadAndInstall(
    AppUpdate update, {
    required void Function(double progress) onProgress,
  }) async {
    onProgress(0.5);
    final error = installError;
    if (error != null) throw error;
    onProgress(1);
    installed$.add(update);
  }

  /// What Google Play has, and what the user answers to its screen.
  int? store;
  bool acceptsStore = true;
  int storeOpened = 0;

  @override
  Future<int?> storeVersion() async => store;
  @override
  Future<bool> openStoreUpdate() async {
    storeOpened++;
    return acceptsStore;
  }

  @override
  Future<({int versionCode, DateTime at})?> postponed() async => postponedValue;
  @override
  Future<void> savePostponed(int versionCode, DateTime at) async =>
      postponedValue = (versionCode: versionCode, at: at);
}

AppUpdate sampleUpdate({
  int versionCode = 2,
  Map<String, String> notes = const {'en': 'News'},
}) => AppUpdate(
  versionCode: versionCode,
  versionName: '1.0.$versionCode',
  apkUrl: 'https://example.com/anix.apk',
  sha256: 'a' * 64,
  notes: notes,
);
