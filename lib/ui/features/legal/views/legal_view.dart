import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

enum LegalDocument { privacy, terms }

/// The privacy policy or the terms of use, from `assets/legal/` in the app's
/// language: paragraphs, `## ` titles and `- ` items, one per line.
class LegalView extends StatefulWidget {
  const LegalView({super.key, required this.document});

  final LegalDocument document;

  @override
  State<LegalView> createState() => _LegalViewState();
}

class _LegalViewState extends State<LegalView> {
  Future<String>? _text;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = context.l10n.localeName.split('_').first;
    _text = DefaultAssetBundle.of(
      context,
    ).loadString('assets/legal/${widget.document.name}_$language.md');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.amoledBlack,
      appBar: AppBar(
        title: Text(
          widget.document == LegalDocument.privacy
              ? context.l10n.privacyPolicy
              : context.l10n.termsOfUse,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: FutureBuilder<String>(
          future: _text,
          builder: (context, snapshot) {
            final lines = [
              for (final line in (snapshot.data ?? '').split('\n'))
                if (line.trim().isNotEmpty) line.trim(),
            ];
            return SelectionArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                children: [for (final line in lines) _line(line)],
              ),
            );
          },
        ),
      ),
    );
  }

  static Widget _line(String line) {
    if (line.startsWith('## ')) {
      return Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 6),
        child: Text(
          line.substring(3),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        line.startsWith('- ') ? '•  ${line.substring(2)}' : line,
        style: const TextStyle(
          fontSize: 14,
          height: 1.5,
          color: AppTheme.textSecondary,
        ),
      ),
    );
  }
}
