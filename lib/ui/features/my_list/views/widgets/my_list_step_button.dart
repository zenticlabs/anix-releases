import 'dart:async';
import 'dart:math' as math;

import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:flutter/material.dart';

/// The drawing of a row's button: a plus that marks the next episode, or a
/// play that starts the title. Its row takes the tap and says what happened.
class MyListStepButton extends StatefulWidget {
  const MyListStepButton({
    super.key,
    this.isPlay = false,
    this.isFirst = false,
    required this.progress,
    required this.isPressed,
    required this.turns,
    required this.taps,
    this.isDim = false,
    this.isFinished = false,
    this.isCrossGone = false,
    this.isBare = false,
    this.scale = 1,
  });

  final bool isPlay;

  /// The button of the large first title, which always shows its progress: on
  /// the others, whose line already tells it, only a tap does for a moment.
  final bool isFirst;

  /// 0–1; null when the title's length is unknown.
  final double? progress;
  final bool isPressed;

  /// Quarters of a turn the plus has made: one more for each episode marked,
  /// one less for each taken back.
  final int turns;

  /// How many times it was tapped; each one sends a wave out.
  final int taps;

  /// Nothing to mark now.
  final bool isDim;

  /// The X of a finished title is in the plus's place.
  final bool isFinished;

  /// The X flew away.
  final bool isCrossGone;

  /// On the foot of a cover: only the plus, which a tap lights for a moment.
  final bool isBare;

  /// Of its drawing; a finger has the same place.
  final double scale;

  static const double size = 48;

  /// Of its disc: as tall as the open tab's pill.
  static const double radius = 18;

  /// Of the plus and of the progress, one drawing.
  static const double line = 1.6;

  /// How long a tap lights the progress.
  static const Duration lightTime = Duration(milliseconds: 1100);
  static const Duration bareLightTime = Duration(milliseconds: 450);

  /// The app's answer to a finger: out fast, then settling.
  static const Curve curve = Cubic(0.23, 1, 0.32, 1);

  @override
  State<MyListStepButton> createState() => _MyListStepButtonState();
}

class _MyListStepButtonState extends State<MyListStepButton> {
  Timer? _lightTimer;
  bool _isLit = false;

  @override
  void didUpdateWidget(MyListStepButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.taps == widget.taps) return;
    _lightTimer?.cancel();
    _isLit = !widget.isFinished;
    if (!_isLit) return;
    _lightTimer = Timer(
      widget.isBare
          ? MyListStepButton.bareLightTime
          : MyListStepButton.lightTime,
      () => setState(() => _isLit = false),
    );
  }

  @override
  void dispose() {
    _lightTimer?.cancel();
    super.dispose();
  }

  Duration _time(int milliseconds) =>
      AppMotion.of(context, Duration(milliseconds: milliseconds));

  bool get _hasMark =>
      !widget.isBare &&
      !widget.isPlay &&
      !widget.isFinished &&
      !widget.isDim &&
      widget.progress != null &&
      (_isLit || widget.isFirst);

  @override
  Widget build(BuildContext context) {
    final isDim = widget.isDim;
    final hasDisc = !widget.isBare && !isDim && !widget.isFinished;
    final hasMark = _hasMark;
    // With nothing to mark, only a grey plus is left, once the number has
    // rolled and the wave is gone.
    final dimTime = _time(1000);
    const dimCurve = Interval(0.8, 1);
    return AnimatedScale(
      scale: widget.scale * (widget.isPressed ? 0.9 : 1),
      duration: _time(140),
      curve: MyListStepButton.curve,
      child: SizedBox.square(
        dimension: MyListStepButton.size,
        child: Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            AnimatedOpacity(
              opacity: hasDisc ? 1 : 0,
              duration: isDim ? dimTime : _time(440),
              curve: isDim ? dimCurve : const Interval(0.45, 1),
              child: const CustomPaint(painter: _DiscPainter()),
            ),
            AnimatedOpacity(
              opacity: hasMark ? 1 : 0,
              duration: isDim
                  ? dimTime
                  : _time(
                      hasMark
                          ? 120
                          : widget.isFinished
                          ? 90
                          : 320,
                    ),
              curve: isDim ? dimCurve : Curves.linear,
              child: _progress(),
            ),
            if (!widget.isBare)
              _Wave(
                taps: widget.taps,
                color: widget.isFinished
                    ? HorizonColors.finish
                    : HorizonColors.accent,
              ),
            if (widget.isPlay)
              Center(
                child: Icon(AppIcons.playOutline, size: 16, color: _plusColor),
              )
            else if (widget.isFinished)
              Visibility(visible: !widget.isCrossGone, child: const _CrossPop())
            else
              AnimatedRotation(
                turns: widget.turns / 4,
                duration: _time(420),
                curve: MyListStepButton.curve,
                child: TweenAnimationBuilder<Color?>(
                  tween: ColorTween(end: _plusColor),
                  duration: isDim ? dimTime : _time(200),
                  curve: isDim ? dimCurve : Curves.linear,
                  builder: (context, color, _) =>
                      CustomPaint(painter: _PlusPainter(color!)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color get _plusColor => widget.isDim
      // A cover has no place for a button that does nothing.
      ? (widget.isBare
            ? HorizonStepColors.plus.withValues(alpha: 0)
            : HorizonColors.textFaint)
      : widget.isBare && _isLit
      ? HorizonColors.accent
      : HorizonStepColors.plus;

  /// The progress, which a tap lights for a moment.
  Widget _progress() => TweenAnimationBuilder<double>(
    tween: Tween(end: widget.progress ?? 0),
    duration: _time(320),
    curve: MyListStepButton.curve,
    builder: (context, progress, _) => TweenAnimationBuilder<double>(
      tween: Tween(end: _isLit ? 1 : 0),
      duration: _time(_isLit ? 120 : 420),
      builder: (context, light, _) => CustomPaint(
        painter: _ProgressPainter(
          progress,
          Color.lerp(HorizonStepColors.progress, HorizonColors.accent, light)!,
        ),
      ),
    ),
  );
}

/// The amber X: Suri's earring, the sign of a finished title.
class FinishCross extends StatelessWidget {
  const FinishCross({super.key});

  @override
  Widget build(BuildContext context) =>
      const CustomPaint(painter: _CrossPainter(), child: SizedBox.expand());
}

/// The X comes up a little too large and settles.
class _CrossPop extends StatelessWidget {
  const _CrossPop();

  static final _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0.65, end: 1.18), weight: 55),
    TweenSequenceItem(tween: Tween(begin: 1.18, end: 1), weight: 45),
  ]);

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: AppMotion.of(context, const Duration(milliseconds: 240)),
    curve: MyListStepButton.curve,
    builder: (context, t, child) =>
        Transform.scale(scale: _scale.transform(t), child: child),
    child: const FinishCross(),
  );
}

class _Wave extends StatefulWidget {
  const _Wave({required this.taps, required this.color});

  final int taps;
  final Color color;

  @override
  State<_Wave> createState() => _WaveState();
}

class _WaveState extends State<_Wave> with SingleTickerProviderStateMixin {
  late final _wave = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
    value: 1,
  );

  @override
  void didUpdateWidget(_Wave oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.taps != widget.taps &&
        !MediaQuery.disableAnimationsOf(context)) {
      _wave.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _WavePainter(_wave, widget.color));
}

class _WavePainter extends CustomPainter {
  _WavePainter(this.wave, this.color) : super(repaint: wave);

  final Animation<double> wave;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (wave.isCompleted) return;
    final t = MyListStepButton.curve.transform(wave.value);
    canvas.drawCircle(
      size.center(Offset.zero),
      (MyListStepButton.radius - 1) * (0.95 + 0.41 * t),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = color.withValues(alpha: 0.75 * (1 - t)),
    );
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.color != color;
}

class _DiscPainter extends CustomPainter {
  const _DiscPainter();

  @override
  void paint(Canvas canvas, Size size) => canvas.drawCircle(
    size.center(Offset.zero),
    MyListStepButton.radius,
    // A tone under the top's capsules: there is one in every row.
    Paint()..color = HorizonColors.panel,
  );

  @override
  bool shouldRepaint(_DiscPainter old) => false;
}

class _ProgressPainter extends CustomPainter {
  const _ProgressPainter(this.progress, this.color);

  /// 0–1.
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    canvas.drawArc(
      Rect.fromCircle(
        center: size.center(Offset.zero),
        radius: MyListStepButton.radius - MyListStepButton.line / 2,
      ),
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = MyListStepButton.line
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_ProgressPainter old) =>
      old.progress != progress || old.color != color;
}

class _PlusPainter extends CustomPainter {
  const _PlusPainter(this.color);

  final Color color;

  static const double _arm = 6;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final paint = Paint()
      ..strokeWidth = MyListStepButton.line
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas
      ..drawLine(center.translate(-_arm, 0), center.translate(_arm, 0), paint)
      ..drawLine(center.translate(0, -_arm), center.translate(0, _arm), paint);
  }

  @override
  bool shouldRepaint(_PlusPainter old) => old.color != color;
}

class _CrossPainter extends CustomPainter {
  const _CrossPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final arm = 11 / math.sqrt2 * size.width / MyListStepButton.size;
    final center = size.center(Offset.zero);
    final paint = Paint()
      ..strokeWidth = 5 * size.width / MyListStepButton.size
      ..color = HorizonColors.finish;
    canvas
      ..drawLine(
        center.translate(-arm, -arm),
        center.translate(arm, arm),
        paint,
      )
      ..drawLine(
        center.translate(arm, -arm),
        center.translate(-arm, arm),
        paint,
      );
  }

  @override
  bool shouldRepaint(_CrossPainter old) => false;
}
