import 'dart:async';

import 'package:anix/app.dart';
import 'package:anix/core/config/app_config.dart';
import 'package:anix/phone_notifications_background.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(initializePhoneNotificationsBackground());
  // The default keeps 200 images: less than a long list, which would download
  // its covers again every time it is scrolled.
  CachedNetworkImageProvider.defaultCacheManager = CacheManager(
    Config(DefaultCacheManager.key, maxNrOfCacheObjects: 1000),
  );
  // Crash reports from release builds only, without personal data: the
  // stack, app version, Android version and phone model.
  if (!kReleaseMode || AppConfig.sentryDsn.isEmpty) {
    runApp(const AniXApp());
    return;
  }
  await SentryFlutter.init((options) {
    options.dsn = AppConfig.sentryDsn;
    options.sendDefaultPii = false;
    options.attachScreenshot = false;
    options.attachViewHierarchy = false;
  }, appRunner: () => runApp(const AniXApp()));
}
