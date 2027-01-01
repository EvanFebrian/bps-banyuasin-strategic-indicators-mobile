import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Kolom input solid dengan teks >= 16sp, label jelas, dan tombol hapus >= 48dp.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    this.label,
    this.hintText,
    this.helperText,
    this.prefixIcon,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.maxLines = 1,
    this.textCapitalization = TextCapitalization.none,
  });

  final TextEditingController controller;
  final String? label;
  final String? hintText;
  final String? helperText;
  final IconData? prefixIcon;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final int maxLines;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    final textColor = AppTokens.onSurface(context);
    final mutedColor = AppTokens.onSurfaceMuted(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null && label!.isNotEmpty) ...[
          Text(
            label!,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
          const SizedBox(height: 8),
        ],
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) {
            final showClear = onClear != null && value.text.isNotEmpty;
            return TextFormField(
              controller: controller,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              textCapitalization: textCapitalization,
              maxLines: maxLines,
              onChanged: onChanged,
              onFieldSubmitted: onSubmitted,
              validator: validator,
              style: TextStyle(
                fontSize: 16,
                color: textColor,
                height: 1.4,
              ),
              decoration: InputDecoration(
                hintText: hintText,
                helperText: helperText,
                helperMaxLines: 2,
                errorMaxLines: 3,
                prefixIcon: prefixIcon != null
                    ? Icon(prefixIcon, color: mutedColor, size: 22)
                    : null,
                suffixIcon: showClear
                    ? IconButton(
                        tooltip: 'Hapus teks',
                        onPressed: onClear,
                        icon: Icon(Icons.close_rounded, color: mutedColor),
                      )
                    : null,
              ),
            );
          },
        ),
      ],
    );
  }
}
