import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:flutter/material.dart';

/// The field that takes the place of the list's top while searching.
class MyListSearchField extends StatelessWidget {
  const MyListSearchField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.hint,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final String hint;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontFamily: AppTheme.fontFamily,
      fontSize: 15,
      fontWeight: FontWeight.w500,
      color: HorizonColors.text,
    );
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(22),
      borderSide: BorderSide(color: color, width: 1.5),
    );
    return TextField(
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: style,
      cursorColor: HorizonColors.accent,
      decoration: InputDecoration(
        isDense: true,
        fillColor: HorizonColors.control,
        hintText: hint,
        hintMaxLines: 1,
        hintStyle: style.copyWith(color: HorizonColors.textSoft),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        enabledBorder: border(HorizonColors.control),
        focusedBorder: border(HorizonColors.accent),
      ),
    );
  }
}
