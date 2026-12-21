import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_text_style.dart';

/// Penyuntingan keterangan di tempat dengan keyboard sistem.
class DescriptionEditor extends StatelessWidget {
  const DescriptionEditor({
    super.key,
    required this.controller,
    required this.onDone,
  });

  final TextEditingController controller;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
      child: TextField(
        controller: controller,
        autofocus: true,
        maxLines: 1,
        textAlign: TextAlign.center,
        textInputAction: TextInputAction.done,
        keyboardAppearance: Brightness.dark,
        inputFormatters: [LengthLimitingTextInputFormatter(200)],
        onSubmitted: (_) => onDone(),
        style: AppTextStyles.bodyPrimary,
        cursorColor: AppColors.primary,
        cursorWidth: 8,
        cursorRadius: Radius.zero,
        decoration: const InputDecoration(
          isDense: true,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
          contentPadding: EdgeInsets.symmetric(vertical: 4),
        ),
      ),
    );
  }
}
