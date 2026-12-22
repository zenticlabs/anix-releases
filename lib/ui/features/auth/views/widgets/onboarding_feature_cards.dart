import 'dart:math' as math;

import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// The floating cards (progress, score, feed, Duo) that show what the app
/// does, laid out over [OnboardingHero].
class OnboardingFeatureCards extends StatelessWidget {
  const OnboardingFeatureCards({
    super.key,
    required this.topInset,
    required this.showSecondaryCards,
  });

  final double topInset;
  final bool showSecondaryCards;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: topInset + 12,
          left: 16,
          child: const _Tilted(angle: -3, child: _ProgressCard()),
        ),
        Positioned(
          top: topInset + 28,
          right: 20,
          child: const _Tilted(angle: 4, child: _ScoreChip()),
        ),
        if (showSecondaryCards) ...[
          Positioned(
            top: topInset + 110,
            left: 22,
            child: const _Tilted(angle: 2, child: _FeedCard()),
          ),
          Positioned(
            top: topInset + 88,
            right: 14,
            child: const _Tilted(angle: -3, child: _DuoCard()),
          ),
        ],
      ],
    );
  }
}

class _Tilted extends StatelessWidget {
  const _Tilted({required this.angle, required this.child});

  final double angle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(angle: angle * math.pi / 180, child: child);
  }
}

class _FloatingCard extends StatelessWidget {
  const _FloatingCard({
    required this.child,
    this.width,
    this.padding = const EdgeInsets.all(10),
    this.radius = 16,
    this.borderColor = AppTheme.borderSubtle,
  });

  final Widget child;
  final double? width;
  final EdgeInsets padding;
  final double radius;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: padding,
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor),
        boxShadow: const [
          BoxShadow(
            color: Color(0x8C000000),
            blurRadius: 30,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

const _labelStyle = TextStyle(
  fontSize: 11,
  fontWeight: FontWeight.w600,
  color: AppTheme.textSecondary,
  height: 1.2,
);

class _ProgressCard extends StatelessWidget {
  const _ProgressCard();

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return _FloatingCard(
      width: 172,
      child: Row(
        children: [
          Container(
            width: 36,
            height: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(7),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [primary, const Color(0xFF1D4E89)],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.watching, style: _labelStyle),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.l10n.onboardingDemoProgress,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                          fontFeatures: AppTheme.tabularFigures,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: primary,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '+1',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: 0.5,
                    minHeight: 4,
                    color: primary,
                    backgroundColor: AppTheme.borderSubtle,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreChip extends StatelessWidget {
  const _ScoreChip();

  @override
  Widget build(BuildContext context) {
    return const _FloatingCard(
      radius: 999,
      borderColor: Color(0xFF4A3A16),
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(AppIcons.star, size: 15, color: AppTheme.scoreAmber),
          SizedBox(width: 5),
          Text(
            '8,5',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppTheme.scoreAmber,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedCard extends StatelessWidget {
  const _FeedCard();

  @override
  Widget build(BuildContext context) {
    return _FloatingCard(
      width: 160,
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      child: Row(
        children: [
          _PersonAvatar.red(),
          SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.onboardingDemoFeedLabel, style: _labelStyle),
                SizedBox(height: 1),
                Text(
                  context.l10n.onboardingDemoFeedText,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DuoCard extends StatelessWidget {
  const _DuoCard();

  @override
  Widget build(BuildContext context) {
    return _FloatingCard(
      width: 96,
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 44,
            height: 28,
            child: Stack(
              children: [
                _PersonAvatar.blue(),
                Positioned(left: 16, child: _PersonAvatar.red()),
              ],
            ),
          ),
          SizedBox(height: 4),
          Text(
            '87%',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              height: 1,
              color: AppTheme.textPrimary,
            ),
          ),
          SizedBox(height: 4),
          Text(context.l10n.onboardingDemoDuoLabel, style: _labelStyle),
        ],
      ),
    );
  }
}

/// A drawn avatar for the example cards; not a real user.
class _PersonAvatar extends StatelessWidget {
  const _PersonAvatar.blue()
    : background = const Color(0xFF3DB4F2),
      skin = const Color(0xFFF1C7A1),
      hair = const Color(0xFF2B2B33),
      body = const Color(0xFF1F4E7A),
      longHair = false;

  const _PersonAvatar.red()
    : background = AppTheme.scoreAmber,
      skin = const Color(0xFFC98B5E),
      hair = const Color(0xFFE5484D),
      body = const Color(0xFF6B3A0A),
      longHair = true;

  final Color background;
  final Color skin;
  final Color hair;
  final Color body;
  final bool longHair;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppTheme.surfaceElevated, width: 2),
      ),
      child: ClipOval(
        child: CustomPaint(
          painter: _PersonPainter(
            background: background,
            skin: skin,
            hair: hair,
            body: body,
            longHair: longHair,
          ),
        ),
      ),
    );
  }
}

class _PersonPainter extends CustomPainter {
  const _PersonPainter({
    required this.background,
    required this.skin,
    required this.hair,
    required this.body,
    required this.longHair,
  });

  final Color background;
  final Color skin;
  final Color hair;
  final Color body;
  final bool longHair;

  @override
  void paint(Canvas canvas, Size size) {
    // Desenhado numa grade de 24x24 e escalado.
    final s = size.width / 24;
    canvas.scale(s);
    final paint = Paint()..isAntiAlias = true;

    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 24, 24),
      paint..color = background,
    );
    if (longHair) {
      canvas.drawRRect(
        RRect.fromLTRBAndCorners(
          5.5,
          4.5,
          18.5,
          19,
          topLeft: const Radius.circular(6.5),
          topRight: const Radius.circular(6.5),
        ),
        paint..color = hair,
      );
    }
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(12, 25), width: 18, height: 14),
      paint..color = body,
    );
    canvas.drawCircle(const Offset(12, 12), 5.5, paint..color = skin);
    final cap = Rect.fromCircle(
      center: Offset(12, longHair ? 10.6 : 11.2),
      radius: longHair ? 5.6 : 5.9,
    );
    canvas.drawArc(cap, math.pi, math.pi, true, paint..color = hair);
  }

  @override
  bool shouldRepaint(_PersonPainter oldDelegate) =>
      oldDelegate.background != background ||
      oldDelegate.skin != skin ||
      oldDelegate.hair != hair ||
      oldDelegate.body != body ||
      oldDelegate.longHair != longHair;
}
