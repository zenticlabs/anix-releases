import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/people/views/widgets/person_sheet.dart';
import 'package:flutter/material.dart';

/// A title, character or person in a [PersonCoverRow].
typedef PersonCoverItem = ({
  String? imageUrl,
  String? colorHex,
  String name,
  String? note,
  VoidCallback onTap,
});

/// Pictures with a name and maybe a note, sideways up to the sheet's edges.
class PersonCoverRow extends StatelessWidget {
  const PersonCoverRow({
    super.key,
    required this.title,
    required this.items,
    this.coverWidth = 96,
  });

  final String title;
  final List<PersonCoverItem> items;
  final double coverWidth;

  static const TextStyle _nameStyle = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 1.2,
    color: AppTheme.textPrimary,
  );
  static const TextStyle _noteStyle = TextStyle(
    fontSize: 10.5,
    height: 1.2,
    color: AppTheme.textSecondary,
  );

  @override
  Widget build(BuildContext context) {
    final coverHeight = coverWidth * 4 / 3;
    final hasNotes = items.any((item) => item.note != null);
    final scaler = MediaQuery.textScalerOf(context);
    final textHeight =
        2 * (scaler.scale(11) * 1.2).ceilToDouble() +
        (hasNotes ? 2 + (scaler.scale(10.5) * 1.2).ceilToDouble() : 0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: personSheetInset),
          child: Text(title, style: AppTheme.subSectionTitleStyle),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: coverHeight + 5 + textHeight + 2,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: personSheetInset),
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final item = items[index];
              final note = item.note;
              return Semantics(
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: item.onTap,
                  child: SizedBox(
                    width: coverWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MediaCover(
                          imageUrl: item.imageUrl,
                          coverColorHex: item.colorHex,
                          width: coverWidth,
                          height: coverHeight,
                          borderRadius: 12,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          item.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: _nameStyle,
                        ),
                        if (note != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            note,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _noteStyle,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
