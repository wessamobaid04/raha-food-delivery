import 'package:flutter/cupertino.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/grouped_section.dart';
import '../../data/catalog.dart';
import '../../l10n/l10n.dart';
import '../../state/app_scope.dart';
import '../../state/shell_controller.dart';
import '../shared/large_title_bar.dart';
import 'widgets/store_widgets.dart';

class StoresTab extends StatefulWidget {
  const StoresTab({super.key, required this.scrollController});

  final ScrollController scrollController;

  @override
  State<StoresTab> createState() => _StoresTabState();
}

class _StoresTabState extends State<StoresTab> {
  final _query = TextEditingController();
  final _searchFocus = FocusNode();
  ShellController? _shellOrNull;
  int _handledFocusRequests = 0;

  ShellController get _shell => _shellOrNull!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final shell = AppScope.of(context).shell;
    if (shell == _shellOrNull) return;
    _shellOrNull?.removeListener(_onShellChanged);
    _shellOrNull = shell..addListener(_onShellChanged);
    _handledFocusRequests = shell.searchFocusRequests;
  }

  @override
  void dispose() {
    _shellOrNull?.removeListener(_onShellChanged);
    _query.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _onShellChanged() {
    if (_shell.tab != AppTab.stores) {
      _searchFocus.unfocus();
      return;
    }
    if (_shell.searchFocusRequests != _handledFocusRequests) {
      _handledFocusRequests = _shell.searchFocusRequests;
      // Wait for the tab to become visible before focusing.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _searchFocus.requestFocus();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;

    return ListenableBuilder(
      listenable: Listenable.merge([_shell, _query]),
      builder: (context, _) {
        final results = Catalog.search(
          _query.text,
          category: _shell.storeCategory,
        );

        return CustomScrollView(
          controller: widget.scrollController,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            LargeTitleBar(title: l10n.storesTitle, heroTag: AppTab.stores),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: CupertinoSearchTextField(
                  controller: _query,
                  focusNode: _searchFocus,
                  placeholder: l10n.searchPlaceholder,
                  style: AppText.body.copyWith(color: c.label),
                  placeholderStyle: AppText.body.copyWith(
                    color: c.secondaryLabel,
                  ),
                  backgroundColor: c.fill,
                  borderRadius: BorderRadius.circular(14),
                  padding: const EdgeInsetsDirectional.fromSTEB(6, 11, 6, 11),
                  itemSize: 20,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: CategoryChips(
                  selected: _shell.storeCategory,
                  onSelected: _shell.setStoreCategory,
                ),
              ),
            ),
            if (results.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.paddingOf(context).bottom,
                  ),
                  child: EmptyState(
                    icon: CupertinoIcons.search,
                    title: l10n.storesNoResultsTitle,
                    message: l10n.storesNoResultsMessage(_query.text.trim()),
                  ),
                ),
              )
            else ...[
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverToBoxAdapter(
                  child: GroupedSection(
                    dividerIndent: 98,
                    children: [
                      for (final result in results)
                        StoreRow(
                          store: result.store,
                          matchedDish: result.matchedDish,
                        ),
                    ],
                  ),
                ),
              ),
              const TabBarSpacer(),
            ],
          ],
        );
      },
    );
  }
}
