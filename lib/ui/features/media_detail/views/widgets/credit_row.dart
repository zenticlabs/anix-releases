import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:flutter/material.dart';

/// Someone in a title or behind it: photo, name and part. With [voice], who
/// voices them stands at the right, a tap of its own.
class CreditRow extends StatelessWidget {
  const CreditRow({
    super.key,
    required this.name,
    required this.role,
    required this.imageUrl,
    required this.onTap,
    this.voice,
  });

  final String name;
  final String role;
  final String? imageUrl;
  final VoidCallback onTap;
  final ({String name, String? imageUrl, VoidCallback onTap})? voice;

  static Widget _photo(String? url, double width, double height) => MediaCover(
    imageUrl: url,
    width: width,
    height: height,
    borderRadius: 10,
    alignment: Alignment.topCenter,
    hero: false,
  );

  @override
  Widget build(BuildContext context) {
    final voice = this.voice;
    return Row(
      children: [
        Expanded(
          flex: 5,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                spacing: 12,
                children: [
                  _photo(imageUrl, 50, 62),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(
                          name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Text(
                          role,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (voice != null) ...[
          const SizedBox(width: 10),
          Expanded(
            flex: 4,
            child: InkWell(
              onTap: voice.onTap,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: Row(
                  spacing: 10,
                  children: [
                    Expanded(
                      child: Text(
                        voice.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    _photo(voice.imageUrl, 46, 58),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
