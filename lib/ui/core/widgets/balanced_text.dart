import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Text whose lines end up about as long as each other, so that a title never
/// leaves one short word alone on its last line. A render object, so it works
/// inside an [IntrinsicHeight].
class BalancedText extends SingleChildRenderObjectWidget {
  BalancedText(
    String text, {
    super.key,
    required TextStyle style,
    required int maxLines,
    TextAlign? textAlign,
  }) : super(
         child: Text(
           text,
           style: style,
           maxLines: maxLines,
           textAlign: textAlign,
           overflow: TextOverflow.ellipsis,
         ),
       );

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderBalancedText();
}

class _RenderBalancedText extends RenderProxyBox {
  @override
  void performLayout() {
    super.performLayout();
    final text = child;
    // A cut title already fills its lines, and a short one has a single line.
    if (text is! RenderParagraph ||
        text.didExceedMaxLines ||
        text.getMaxIntrinsicWidth(double.infinity) <= constraints.maxWidth) {
      return;
    }

    final loose = constraints.loosen();
    final height = text.size.height;
    var high = text.size.width;
    // Narrower than half, no text keeps its number of lines; narrower than its
    // longest word, that word would break.
    var low = math.max(
      high / 2,
      text.getMinIntrinsicWidth(double.infinity).ceilToDouble(),
    );
    while (high - low > 2) {
      final middle = (low + high) / 2;
      text.layout(loose.copyWith(maxWidth: middle), parentUsesSize: true);
      final fits = !text.didExceedMaxLines && text.size.height <= height;
      fits ? high = middle : low = middle;
    }
    text.layout(
      loose.copyWith(maxWidth: high.ceilToDouble().clamp(0, loose.maxWidth)),
      parentUsesSize: true,
    );
    size = constraints.constrain(text.size);
  }
}
