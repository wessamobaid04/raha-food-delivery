import 'package:country_picker/country_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/pressable.dart';
import '../../l10n/l10n.dart';

/// Syria, the default calling code for a Damascus app.
final defaultCountry = Country.parse('SY');

/// A phone number row for a [GroupedSection]: a country button showing the
/// flag and calling code, then the number itself.
class PhoneField extends StatelessWidget {
  const PhoneField({
    super.key,
    required this.controller,
    required this.country,
    required this.onCountryChanged,
    this.validator,
    this.focusNode,
    this.textInputAction,
    this.onFieldSubmitted,
    this.enabled = true,
  });

  final TextEditingController controller;
  final Country country;
  final ValueChanged<Country> onCountryChanged;
  final FormFieldValidator<String>? validator;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final bool enabled;

  void _pickCountry(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    HapticFeedback.selectionClick();
    showCountryPicker(
      context: context,
      showPhoneCode: true,
      favorite: const ['SY', 'LB', 'JO', 'IQ', 'TR', 'AE', 'SA', 'EG', 'DE'],
      onSelect: onCountryChanged,
      countryListTheme: CountryListThemeData(
        backgroundColor: c.groupedBackground,
        bottomSheetHeight: MediaQuery.sizeOf(context).height * 0.75,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        textStyle: AppText.body.copyWith(color: c.label),
        searchTextStyle: AppText.body.copyWith(color: c.label),
        inputDecoration: InputDecoration(
          hintText: l10n.searchCountry,
          hintStyle: AppText.body.copyWith(color: c.secondaryLabel),
          prefixIcon: Icon(CupertinoIcons.search, color: c.secondaryLabel),
          filled: true,
          fillColor: c.card,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(999),
            borderSide: BorderSide(color: c.separator),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(999),
            borderSide: BorderSide(color: c.separator),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(999),
            borderSide: BorderSide(color: c.accent, width: 1.5),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 12, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Pressable(
              onPressed: enabled ? () => _pickCountry(context) : null,
              pressedScale: 0.94,
              semanticLabel: '${l10n.chooseCountry}، +${country.phoneCode}',
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: ShapeDecoration(
                  color: c.fill,
                  shape: const StadiumBorder(),
                ),
                child: ExcludeSemantics(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        country.flagEmoji,
                        style: const TextStyle(fontSize: 20),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '+${country.phoneCode}',
                        textDirection: TextDirection.ltr,
                        style: AppText.callout.copyWith(
                          color: c.label,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        CupertinoIcons.chevron_down,
                        size: 13,
                        color: c.secondaryLabel,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextFormField(
              controller: controller,
              focusNode: focusNode,
              validator: validator,
              enabled: enabled,
              keyboardType: TextInputType.phone,
              textInputAction: textInputAction,
              autofillHints: const [AutofillHints.telephoneNumberNational],
              onFieldSubmitted: onFieldSubmitted,
              inputFormatters: [LengthLimitingTextInputFormatter(20)],
              // Digits read left to right even in an Arabic form.
              textDirection: TextDirection.ltr,
              textAlign: rtl ? TextAlign.end : TextAlign.start,
              style: AppText.body.copyWith(color: c.label),
              decoration: InputDecoration(
                hintText: l10n.fieldPhone,
                hintTextDirection: TextDirection.ltr,
                isDense: true,
                errorMaxLines: 2,
                contentPadding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
