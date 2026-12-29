import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/grouped_section.dart';
import '../../l10n/l10n.dart';

Future<void> showHelpSheet(BuildContext context) {
  return showCupertinoSheet<void>(
    context: context,
    showDragHandle: true,
    scrollableBuilder:
        (context, scrollController) =>
            _HelpSheet(scrollController: scrollController),
  );
}

class _HelpSheet extends StatelessWidget {
  const _HelpSheet({required this.scrollController});

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final faqs = [
      (l10n.helpTrackQuestion, l10n.helpTrackAnswer),
      (l10n.helpPaymentQuestion, l10n.helpPaymentAnswer),
      (l10n.helpCartQuestion, l10n.helpCartAnswer),
    ];

    return Material(
      color: c.groupedBackground,
      child: ListView(
        controller: scrollController,
        padding: EdgeInsets.fromLTRB(
          16,
          28,
          16,
          MediaQuery.paddingOf(context).bottom + 24,
        ),
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(4, 0, 0, 20),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.helpTitle,
                    style: AppText.title1.copyWith(color: c.label),
                  ),
                ),
                AppIconButton(
                  icon: CupertinoIcons.xmark,
                  semanticLabel: l10n.commonClose,
                  size: 32,
                  foreground: c.secondaryLabel,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          GroupedSection(
            dividerIndent: 16,
            children: [
              for (final (question, answer) in faqs)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        question,
                        style: AppText.headline.copyWith(color: c.label),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        answer,
                        style: AppText.subheadline.copyWith(
                          color: c.secondaryLabel,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
