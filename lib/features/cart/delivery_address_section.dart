import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/grouped_section.dart';
import '../../l10n/l10n.dart';
import '../../state/app_scope.dart';

/// Where to deliver. The address is remembered for the next order.
class DeliveryAddressSection extends StatefulWidget {
  const DeliveryAddressSection({super.key});

  @override
  State<DeliveryAddressSection> createState() => _DeliveryAddressSectionState();
}

class _DeliveryAddressSectionState extends State<DeliveryAddressSection> {
  TextEditingController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller ??= TextEditingController(
      text: AppScope.of(context).settings.address,
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final settings = AppScope.of(context).settings;
    final missing = settings.address.trim().isEmpty;

    return GroupedSection(
      header: l10n.cartAddress,
      footer:
          missing
              ? Text(
                l10n.cartAddressMissing,
                style: TextStyle(color: c.destructive),
              )
              : null,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 12, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 15),
                child: Icon(
                  CupertinoIcons.location,
                  size: 21,
                  color: c.secondaryLabel,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: TextField(
                  key: const Key('cart-address'),
                  controller: _controller,
                  onChanged: settings.setAddress,
                  minLines: 1,
                  maxLines: 3,
                  maxLength: 200,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.fullStreetAddress],
                  style: AppText.body.copyWith(color: c.label),
                  decoration: InputDecoration(
                    hintText: l10n.cartAddressPlaceholder,
                    counterText: '',
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
