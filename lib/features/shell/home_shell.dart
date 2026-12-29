import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n.dart';
import '../../state/app_scope.dart';
import '../../state/shell_controller.dart';
import '../account/account_tab.dart';
import '../home/home_tab.dart';
import '../orders/orders_tab.dart';
import '../stores/stores_tab.dart';
import 'glass_tab_bar.dart';

/// The signed-in experience: four tabs behind a floating tab bar. Each tab
/// keeps its scroll position while another is showing.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final _scrollControllers = {
    for (final tab in AppTab.values) tab: ScrollController(),
  };

  @override
  void dispose() {
    for (final controller in _scrollControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _onTabSelected(ShellController shell, AppTab tab) {
    HapticFeedback.selectionClick();
    if (shell.tab == tab) {
      // Tapping the current tab scrolls it back to the top, as on iOS.
      final controller = _scrollControllers[tab]!;
      if (controller.hasClients) {
        controller.animateTo(
          0,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic,
        );
      }
      return;
    }
    shell.select(tab);
  }

  @override
  Widget build(BuildContext context) {
    final shell = AppScope.of(context).shell;
    final l10n = context.l10n;
    final items = [
      GlassTabItem(
        icon: CupertinoIcons.house,
        selectedIcon: CupertinoIcons.house_fill,
        label: l10n.tabHome,
      ),
      GlassTabItem(
        icon: CupertinoIcons.bag,
        selectedIcon: CupertinoIcons.bag_fill,
        label: l10n.tabStores,
      ),
      GlassTabItem(
        icon: CupertinoIcons.cube_box,
        selectedIcon: CupertinoIcons.cube_box_fill,
        label: l10n.tabOrders,
      ),
      GlassTabItem(
        icon: CupertinoIcons.person_crop_circle,
        selectedIcon: CupertinoIcons.person_crop_circle_fill,
        label: l10n.tabAccount,
      ),
    ];

    return ListenableBuilder(
      listenable: shell,
      builder: (context, _) {
        final current = shell.tab;
        return PopScope(
          // Android back from another tab returns to Home before leaving.
          canPop: current == AppTab.home,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) shell.select(AppTab.home);
          },
          child: Scaffold(
            extendBody: true,
            body: IndexedStack(
              index: current.index,
              children: [
                _TabEntrance(
                  active: current == AppTab.home,
                  child: HomeTab(
                    scrollController: _scrollControllers[AppTab.home]!,
                  ),
                ),
                _TabEntrance(
                  active: current == AppTab.stores,
                  child: StoresTab(
                    scrollController: _scrollControllers[AppTab.stores]!,
                  ),
                ),
                _TabEntrance(
                  active: current == AppTab.orders,
                  child: OrdersTab(
                    scrollController: _scrollControllers[AppTab.orders]!,
                  ),
                ),
                _TabEntrance(
                  active: current == AppTab.account,
                  child: AccountTab(
                    scrollController: _scrollControllers[AppTab.account]!,
                  ),
                ),
              ],
            ),
            bottomNavigationBar: GlassTabBar(
              items: items,
              currentIndex: current.index,
              onSelected: (i) => _onTabSelected(shell, AppTab.values[i]),
            ),
          ),
        );
      },
    );
  }
}

/// Plays a short fade, rise and settle each time its tab becomes the
/// current one, so switching tabs feels like moving rather than cutting.
class _TabEntrance extends StatefulWidget {
  const _TabEntrance({required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  State<_TabEntrance> createState() => _TabEntranceState();
}

class _TabEntranceState extends State<_TabEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 360),
    value: 1,
  );
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );

  @override
  void didUpdateWidget(_TabEntrance oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active &&
        !oldWidget.active &&
        !MediaQuery.disableAnimationsOf(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _progress,
      child: AnimatedBuilder(
        animation: _progress,
        builder:
            (context, child) => Transform.translate(
              offset: Offset(0, 14 * (1 - _progress.value)),
              child: Transform.scale(
                scale: 0.985 + 0.015 * _progress.value,
                child: child,
              ),
            ),
        child: widget.child,
      ),
    );
  }
}
