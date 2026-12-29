import 'package:flutter/cupertino.dart';

import '../../core/theme/app_colors.dart';

/// The collapsing large-title navigation bar used at the top of each screen.
/// It stays transparent until content scrolls beneath it, then blurs.
class LargeTitleBar extends StatelessWidget {
  const LargeTitleBar({
    super.key,
    required this.title,
    required this.heroTag,
    this.trailing,
    this.previousPageTitle,
  });

  final String title;

  /// Must be unique per screen; all tabs are alive at once in the shell.
  final Object heroTag;
  final Widget? trailing;

  /// When set, shows a back button labelled with the previous screen.
  final String? previousPageTitle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // The navigation bar only fades its background and hairline in on scroll
    // when it can see the page color it should blend into at rest.
    return CupertinoPageScaffoldBackgroundColor(
      color: c.groupedBackground,
      child: CupertinoSliverNavigationBar(
        heroTag: heroTag,
        transitionBetweenRoutes: false,
        automaticallyImplyLeading: previousPageTitle != null,
        previousPageTitle: previousPageTitle,
        largeTitle: Text(title),
        trailing: trailing,
        backgroundColor: c.groupedBackground.withValues(alpha: 0.82),
        border: Border(bottom: BorderSide(color: c.separator, width: 0)),
      ),
    );
  }
}

/// Vertical space that keeps the end of a tab's content clear of the
/// floating tab bar.
class TabBarSpacer extends StatelessWidget {
  const TabBarSpacer({super.key, this.extra = 24});

  final double extra;

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
    child: SizedBox(height: MediaQuery.paddingOf(context).bottom + extra),
  );
}
