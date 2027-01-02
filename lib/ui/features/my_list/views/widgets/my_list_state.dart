import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:flutter/material.dart';

/// A way out of a [MyListState]; the main one is blue.
typedef MyListStateAction = ({
  String label,
  IconData? icon,
  VoidCallback onTap,
  bool isMain,
});

/// Suri in the place of the titles: what happened, and what to do about it.
class MyListState extends StatelessWidget {
  const MyListState({
    super.key,
    required this.pose,
    required this.title,
    this.message,
    this.actions = const [],
    this.hasMore = false,
  });

  final SuriPose pose;
  final String title;
  final String? message;
  final List<MyListStateAction> actions;

  /// Something comes right under it.
  final bool hasMore;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(20, hasMore ? 16 : 34, 20, hasMore ? 30 : 36),
    child: Column(
      children: [
        SuriIllustration(pose: pose),
        const SizedBox(height: 16),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 20,
            height: 1.25,
            fontWeight: FontWeight.w700,
            letterSpacing: 0,
            color: HorizonColors.text,
          ),
        ),
        if (message case final message?) ...[
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              height: 1.45,
              letterSpacing: 0,
              color: HorizonColors.textSoft,
            ),
          ),
        ],
        if (actions.isNotEmpty) ...[
          // The rest of the gap is the room of the buttons for the finger.
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 6,
            children: [
              for (final action in actions) MyListStateButton(action: action),
            ],
          ),
        ],
      ],
    ),
  );
}

/// A pill of a [MyListState], for what stands under one too.
class MyListStateButton extends StatelessWidget {
  const MyListStateButton({super.key, required this.action});

  final MyListStateAction action;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: action.onTap,
    style: FilledButton.styleFrom(
      backgroundColor: action.isMain
          ? HorizonColors.accent
          : HorizonColors.control,
      foregroundColor: action.isMain ? HorizonColors.page : HorizonColors.text,
      minimumSize: const Size(44, 40),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      tapTargetSize: MaterialTapTargetSize.padded,
      shape: const StadiumBorder(),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (action.icon case final icon?) ...[
          Icon(icon, size: 18),
          const SizedBox(width: 7),
        ],
        Flexible(
          child: Text(
            action.label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              height: 1.3,
              letterSpacing: 0,
              fontWeight: action.isMain ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}
