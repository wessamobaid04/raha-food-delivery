import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// A borderless text field laid out as a row inside a [GroupedSection],
/// with its validation message shown inline under the input.
class GroupedTextField extends StatelessWidget {
  const GroupedTextField({
    super.key,
    required this.controller,
    required this.placeholder,
    required this.icon,
    this.validator,
    this.focusNode,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onFieldSubmitted,
    this.obscureText = false,
    this.leftToRight = false,
    this.trailing,
    this.inputFormatters,
    this.enabled = true,
  });

  final TextEditingController controller;
  final String placeholder;
  final IconData icon;
  final FormFieldValidator<String>? validator;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onFieldSubmitted;
  final bool obscureText;

  /// Email, phone and password input is typed left to right even in an
  /// Arabic interface; it stays aligned with the rest of the form.
  final bool leftToRight;
  final Widget? trailing;
  final List<TextInputFormatter>? inputFormatters;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final uiDirection = Directionality.of(context);
    final mismatched = leftToRight && uiDirection == TextDirection.rtl;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 6, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 15),
            child: Icon(icon, size: 21, color: c.secondaryLabel),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: TextFormField(
              controller: controller,
              focusNode: focusNode,
              validator: validator,
              enabled: enabled,
              obscureText: obscureText,
              autocorrect: !obscureText && !leftToRight,
              enableSuggestions: !obscureText,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              autofillHints: autofillHints,
              inputFormatters: inputFormatters,
              onFieldSubmitted: onFieldSubmitted,
              textDirection: leftToRight ? TextDirection.ltr : null,
              textAlign: mismatched ? TextAlign.end : TextAlign.start,
              style: AppText.body.copyWith(color: c.label),
              decoration: InputDecoration(
                hintText: placeholder,
                // Match the input's direction so the placeholder and the
                // typed text line up on the same side.
                hintTextDirection: leftToRight ? TextDirection.ltr : null,
                isDense: true,
                errorMaxLines: 2,
                contentPadding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
          if (trailing != null)
            Padding(padding: const EdgeInsets.only(top: 4), child: trailing),
        ],
      ),
    );
  }
}
