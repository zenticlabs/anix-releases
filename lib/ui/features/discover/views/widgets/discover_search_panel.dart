import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/search_suggestions.dart';
import 'package:anix/domain/models/user_profile_data.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/discover/view_models/discover_view_model.dart';
import 'package:flutter/material.dart';

/// What Explore shows while the search field has focus: recent searches and
/// trending titles when the field is empty, title and character suggestions
/// while typing.
/// Taps inside it don't count as taps outside the field
/// ([TextFieldTapRegion]), so picking a row doesn't drop the focus first.
class DiscoverSearchPanel extends StatelessWidget {
  const DiscoverSearchPanel({
    super.key,
    required this.viewModel,
    required this.text,
    required this.onSearch,
    required this.onOpenMedia,
    required this.onOpenCharacter,
  });

  final DiscoverViewModel viewModel;

  /// What is typed in the search field.
  final String text;

  /// Runs the full search for a text (a recent search or "see all").
  final ValueChanged<String> onSearch;
  final ValueChanged<Media> onOpenMedia;
  final ValueChanged<UserCharacterFavourite> onOpenCharacter;

  @override
  Widget build(BuildContext context) {
    final query = text.trim();
    return TextFieldTapRegion(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
        children: query.isEmpty ? _idle(context) : _typing(context, query),
      ),
    );
  }

  List<Widget> _idle(BuildContext context) {
    final l10n = context.l10n;
    final recent = viewModel.recentSearches;
    final trending = viewModel.trending.take(8).toList();
    return [
      if (recent.isNotEmpty) ...[
        _Header(
          title: l10n.recentSearches,
          action: TextButton(
            onPressed: viewModel.clearRecentSearches,
            child: Text(l10n.clear),
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final q in recent)
              InputChip(
                key: ValueKey('recent_$q'),
                avatar: const Icon(AppIcons.history, size: 16),
                label: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 180),
                  child: Text(q, overflow: TextOverflow.ellipsis),
                ),
                onPressed: () => onSearch(q),
                onDeleted: () => viewModel.removeRecentSearch(q),
                deleteIcon: const Icon(AppIcons.close, size: 16),
                deleteButtonTooltipMessage: l10n.removeRecentSearch,
              ),
          ],
        ),
        const SizedBox(height: 18),
      ],
      if (trending.isNotEmpty) ...[
        _Header(title: l10n.trendingNow),
        for (final media in trending)
          _MediaRow(
            key: ValueKey('trending_${media.id}'),
            media: media,
            onTap: () => onOpenMedia(media),
          ),
      ],
    ];
  }

  List<Widget> _typing(BuildContext context, String query) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final current = viewModel.suggestionQuery == query;
    final suggestions = current
        ? viewModel.suggestions
        : SearchSuggestions.empty;
    final error = current ? viewModel.suggestionsError : null;
    return [
      _ActionRow(
        icon: AppIcons.search,
        label: l10n.seeAllResultsFor(query),
        onTap: () => onSearch(query),
      ),
      SizedBox(
        height: 2,
        child: viewModel.isLoadingSuggestions
            ? const LinearProgressIndicator(minHeight: 2)
            : null,
      ),
      if (error != null)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Text(
            l10n.errorText(error),
            style: TextStyle(fontSize: 12.5, color: scheme.error),
          ),
        ),
      if (current &&
          error == null &&
          suggestions.isEmpty &&
          !viewModel.isLoadingSuggestions &&
          query.length >= DiscoverViewModel.minSuggestionLength)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Text(
            viewModel.suggestionsPaused
                ? l10n.suggestionsPausedHint
                : l10n.noSuggestionsHint,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppTheme.textSecondary,
            ),
          ),
        ),
      for (final media in suggestions.media)
        _MediaRow(
          key: ValueKey('suggestion_${media.id}'),
          media: media,
          onTap: () => onOpenMedia(media),
        ),
      if (suggestions.characters.isNotEmpty) ...[
        const SizedBox(height: 14),
        _Header(title: l10n.characters),
        for (final hit in suggestions.characters)
          _CharacterRow(
            key: ValueKey('character_${hit.character.id}'),
            hit: hit,
            onTap: () => onOpenCharacter(hit.character),
          ),
      ],
    ];
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 4),
      child: Row(
        children: [
          Expanded(child: Text(title, style: AppTheme.subSectionTitleStyle)),
          ?action,
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Row(
            children: [
              Icon(icon, size: 20, color: scheme.primary),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: scheme.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MediaRow extends StatelessWidget {
  const _MediaRow({super.key, required this.media, required this.onTap});

  final Media media;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final meta = [
      media.formatLabel(context.l10n),
      if (media.releaseYear != null) '${media.releaseYear}',
    ].where((part) => part.isNotEmpty).join(' • ');
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: Row(
          children: [
            MediaCover(
              imageUrl: media.bestCover,
              coverColorHex: media.coverColorHex,
              width: 40,
              height: 56,
              borderRadius: 8,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    media.title.userPreferred,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  if (meta.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      meta,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CharacterRow extends StatelessWidget {
  const _CharacterRow({super.key, required this.hit, required this.onTap});

  final CharacterSuggestion hit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final knownFrom = hit.knownFrom;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: Row(
          children: [
            MediaCover(
              imageUrl: hit.character.imageUrl,
              width: 40,
              height: 40,
              borderRadius: 20,
              hero: false,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hit.character.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  if (knownFrom != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      knownFrom,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
