import 'package:anix/domain/utils/json_reading.dart';
import 'package:anix/domain/utils/post_text.dart';
import 'package:anix/domain/utils/review_text.dart';

/// What an announcement says in one language.
class AniXAnnouncementText {
  AniXAnnouncementText({this.title = '', this.text = ''});

  final String title;

  /// As it was written, with its marks.
  final String text;

  late final List<ReviewBlock> blocks = parsePostText(text);

  bool get isEmpty => title.trim().isEmpty && text.trim().isEmpty;
  bool get isWhole => title.trim().isNotEmpty && text.trim().isNotEmpty;
}

/// What AniX tells everyone in its own forum.
class AniXAnnouncement {
  const AniXAnnouncement({
    required this.id,
    required this.texts,
    this.createdAt = 0,
  });

  /// The languages it can be written in, as the server takes them.
  static const List<String> languages = ['pt', 'en', 'es'];

  final int id;

  /// By language; never empty.
  final Map<String, AniXAnnouncementText> texts;
  final int createdAt;

  /// In [language] or, when it wasn't written in it, in English or whichever
  /// there is.
  AniXAnnouncementText textIn(String language) =>
      texts[language] ?? texts['en'] ?? texts.values.first;

  static AniXAnnouncement? tryParse(Map<String, dynamic> json) {
    final said = json.object('texts');
    final texts = {
      for (final language in languages)
        if (said.objectOrNull(language) case final one?)
          language: AniXAnnouncementText(
            title: one.text('title'),
            text: one.text('text'),
          ),
    };
    if (json.integer('id') <= 0 || texts.isEmpty) return null;
    return AniXAnnouncement(
      id: json.integer('id'),
      texts: texts,
      createdAt: json.integer('created_at'),
    );
  }
}

List<AniXAnnouncement> aniXAnnouncements(
  Map<String, dynamic> json,
  String key,
) => [for (final one in json.objects(key)) ?AniXAnnouncement.tryParse(one)];
