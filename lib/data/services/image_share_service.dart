import 'dart:typed_data';

import 'package:share_plus/share_plus.dart';

/// Hands a picture to the phone's share sheet.
class ImageShareService {
  /// Resolves once the user picked where it goes, or gave up.
  Future<void> sharePng(Uint8List bytes, {required String fileName}) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, mimeType: 'image/png')],
        fileNameOverrides: [fileName],
      ),
    );
  }
}
