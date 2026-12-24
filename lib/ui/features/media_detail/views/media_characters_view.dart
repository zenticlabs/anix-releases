import 'package:anix/domain/models/media_credits.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/features/media_detail/view_models/media_characters_view_model.dart';
import 'package:anix/ui/features/media_detail/views/widgets/credit_list.dart';
import 'package:anix/ui/features/media_detail/views/widgets/credit_row.dart';
import 'package:anix/ui/features/media_detail/views/widgets/open_person.dart';
import 'package:anix/ui/features/media_detail/views/widgets/voice_language_button.dart';
import 'package:flutter/material.dart';

/// Every character of a title, with who voices them.
class MediaCharactersView extends StatelessWidget {
  const MediaCharactersView({
    super.key,
    required this.viewModel,
    required this.mediaId,
  });

  final MediaCharactersViewModel viewModel;
  final int mediaId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return CreditList<MediaCharacter>(
      title: l10n.characters,
      viewModel: viewModel,
      action: (_) => VoiceLanguageButton(
        languages: viewModel.voiceLanguages,
        selected: viewModel.voiceLanguage,
        onPick: viewModel.pickVoiceLanguage,
      ),
      itemBuilder: (context, character) {
        final voice = character.voiceIn(viewModel.voiceLanguage);
        return CreditRow(
          name: character.name,
          role: character.roleLabel(l10n),
          imageUrl: character.imageUrl,
          onTap: () => openCharacter(context, character, mediaId),
          voice: voice == null
              ? null
              : (
                  name: voice.name,
                  imageUrl: voice.imageUrl,
                  onTap: () => openVoice(context, voice, mediaId),
                ),
        );
      },
    );
  }
}
