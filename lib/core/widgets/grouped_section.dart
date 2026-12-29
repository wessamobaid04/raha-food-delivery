import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// An iOS inset grouped section: a rounded card of rows with hairline
/// separators, plus an optional header and footer.
class GroupedSection extends StatelessWidget {
  const GroupedSection({
    super.key,
    required this.children,
    this.header,
    this.footer,
    this.dividerIndent = 58,
  });

  final List<Widget> children;
  final String? header;
  final Widget? footer;

  /// Separators start after the row's leading icon, as in iOS Settings.
  final double dividerIndent;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) rows.add(Divider(indent: dividerIndent));
      rows.add(children[i]);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
            child: Semantics(
              header: true,
              child: Text(
                header!,
                style: AppText.footnote.copyWith(
                  color: c.secondaryLabel,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ClipRSuperellipse(
          borderRadius: BorderRadius.circular(18),
          child: ColoredBox(
            color: c.card,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: rows,
            ),
          ),
        ),
        if (footer != null)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 0),
            child: DefaultTextStyle.merge(
              style: AppText.footnote.copyWith(color: c.secondaryLabel),
              child: footer!,
            ),
          ),
      ],
    );
  }
}

/// Gives a row the gray press highlight of an iOS table cell.
class GroupedTile extends StatelessWidget {
  const GroupedTile({
    super.key,
    required this.child,
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    if (onTap == null) return child;
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          highlightColor: context.colors.fill,
          splashFactory: NoSplash.splashFactory,
          child: child,
        ),
      ),
    );
  }
}

/// A settings-style row: colored icon tile, title, optional value and
/// disclosure chevron.
class GroupedRow extends StatelessWidget {
  const GroupedRow({
    super.key,
    required this.title,
    this.icon,
    this.iconColor,
    this.value,
    this.onTap,
    this.destructive = false,
    this.showChevron = true,
  });

  final String title;
  final IconData? icon;
  final Color? iconColor;
  final String? value;
  final VoidCallback? onTap;
  final bool destructive;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return GroupedTile(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 14, 10),
          child: Row(
            children: [
              if (icon != null) ...[
                Container(
                  width: 30,
                  height: 30,
                  decoration: ShapeDecoration(
                    color: iconColor ?? c.accent,
                    shape: RoundedSuperellipseBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Icon(icon, size: 18, color: const Color(0xFFFFFFFF)),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(
                  title,
                  style: AppText.body.copyWith(
                    color: destructive ? c.destructive : c.label,
                  ),
                ),
              ),
              if (value != null) ...[
                const SizedBox(width: 8),
                Text(
                  value!,
                  style: AppText.body.copyWith(color: c.secondaryLabel),
                ),
              ],
              if (onTap != null && showChevron && !destructive) ...[
                const SizedBox(width: 6),
                Icon(CupertinoIcons.forward, size: 18, color: c.tertiaryLabel),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
