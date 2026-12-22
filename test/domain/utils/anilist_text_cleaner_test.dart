import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/utils/anilist_text_cleaner.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'cleanAniListMarkup and Media.cleanDescription unify HTML, comments, spoilers & entities',
    () {
      const raw =
          '<!-- hidden --><p>Hello &ldquo;World&rdquo; &#39;test&#39; &mdash; &hellip;</p>'
          '~!spoiler!~ ~~~centered~~~ &#8217;&#x27;';
      final cleaned = cleanAniListMarkup(raw);
      expect(cleaned, 'Hello "World" \'test\' — ...\n\nspoiler centered ’\'');

      const media = Media(
        id: 1,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'Test'),
        description: raw,
      );
      expect(media.cleanDescription, cleaned);
    },
  );
}
