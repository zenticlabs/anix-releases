import 'dart:typed_data';

import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/data/services/image_share_service.dart';
import 'package:anix/domain/models/share_card_kind.dart';

/// The pictures people share: the look last picked for each kind, kept on
/// the device, and the way out of the app.
class ShareCardRepository {
  ShareCardRepository({required this._storage, required this._shareService});

  final AuthStorageService _storage;
  final ImageShareService _shareService;

  /// The name of the look last picked for [kind].
  Future<String?> loadStyle(ShareCardKind kind) =>
      _storage.getShareCardStyle(kind.name);

  Future<void> saveStyle(ShareCardKind kind, String style) =>
      _storage.saveShareCardStyle(kind.name, style);

  /// Whether the user wants Suri on the pictures that can go without her.
  Future<bool> loadShowsSuri() => _storage.getShareCardSuri();

  Future<void> saveShowsSuri(bool isShown) =>
      _storage.saveShareCardSuri(isShown);

  Future<void> share(ShareCardKind kind, Uint8List png) =>
      _shareService.sharePng(png, fileName: 'anix-${kind.name}.png');
}
