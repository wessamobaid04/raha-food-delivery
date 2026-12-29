import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_photo.dart';
import '../../core/widgets/grouped_section.dart';
import '../../data/models/store.dart';
import '../../l10n/l10n.dart';
import '../../state/app_scope.dart';
import '../../state/shell_controller.dart';
import '../cart/cart_bar.dart';
import '../cart/cart_sheet.dart';
import '../cart/order_success_dialog.dart';
import 'widgets/menu_item_tile.dart';

class StoreDetailsScreen extends StatefulWidget {
  const StoreDetailsScreen({super.key, required this.store});

  final Store store;

  static Route<void> route(Store store) => CupertinoPageRoute<void>(
    builder: (_) => StoreDetailsScreen(store: store),
  );

  @override
  State<StoreDetailsScreen> createState() => _StoreDetailsScreenState();
}

class _StoreDetailsScreenState extends State<StoreDetailsScreen> {
  static const _headerHeight = 280.0;
  final _scroll = ScrollController();
  bool _collapsed = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final collapsed = _scroll.offset > _headerHeight - kToolbarHeight - 40;
      if (collapsed != _collapsed) setState(() => _collapsed = collapsed);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _openCart() async {
    final order = await showCartSheet(context);
    if (order == null || !mounted) return;
    final track = await showOrderSuccess(context, order);
    if (!track || !mounted) return;
    AppScope.of(context).shell.select(AppTab.orders);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final store = widget.store;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            controller: _scroll,
            slivers: [
              SliverAppBar(
                pinned: true,
                stretch: true,
                expandedHeight: _headerHeight,
                automaticallyImplyLeading: false,
                backgroundColor: c.groupedBackground,
                systemOverlayStyle:
                    _collapsed && !isDark
                        ? SystemUiOverlayStyle.dark
                        : SystemUiOverlayStyle.light,
                shape:
                    _collapsed
                        ? Border(
                          bottom: BorderSide(color: c.separator, width: 0.5),
                        )
                        : null,
                leading: Center(
                  child: AppIconButton(
                    icon: CupertinoIcons.back,
                    semanticLabel: l10n.commonBack,
                    size: 36,
                    background: _collapsed ? c.fill : c.glass,
                    foreground: c.label,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
                leadingWidth: 64,
                title: AnimatedOpacity(
                  opacity: _collapsed ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Text(store.name),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  stretchModes: const [StretchMode.zoomBackground],
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      AppPhoto(
                        store.coverPhotoId,
                        width: MediaQuery.sizeOf(context).width,
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: [0, 0.35],
                            colors: [Color(0x66000000), Color(0x00000000)],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(child: _StoreHeader(store: store)),
              for (final section in store.sections) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      20,
                      28,
                      20,
                      10,
                    ),
                    child: Semantics(
                      header: true,
                      child: Text(
                        section.title,
                        style: AppText.title3.copyWith(color: c.label),
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverToBoxAdapter(
                    child: GroupedSection(
                      dividerIndent: 14,
                      children: [
                        for (final item in section.items)
                          MenuItemTile(store: store, item: item),
                      ],
                    ),
                  ),
                ),
              ],
              SliverToBoxAdapter(child: SizedBox(height: bottomInset + 110)),
            ],
          ),
          PositionedDirectional(
            start: 0,
            end: 0,
            bottom: 0,
            child: CartBar(store: store, onPressed: _openCart),
          ),
        ],
      ),
    );
  }
}

class _StoreHeader extends StatelessWidget {
  const _StoreHeader({required this.store});

  final Store store;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(store.name, style: AppText.title1.copyWith(color: c.label)),
          const SizedBox(height: 4),
          Text(
            store.cuisine,
            style: AppText.subheadline.copyWith(color: c.secondaryLabel),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _InfoPill(
                icon: CupertinoIcons.star_fill,
                iconColor: const Color(0xFFFFB400),
                label:
                    '${context.rating(store.rating)} · ${l10n.ratingCount(store.ratingCount)}',
              ),
              _InfoPill(
                icon: CupertinoIcons.clock_fill,
                iconColor: c.info,
                label: l10n.deliveryTime(
                  store.deliveryMinutesMin,
                  store.deliveryMinutesMax,
                ),
              ),
              _InfoPill(
                icon: CupertinoIcons.car_fill,
                iconColor: store.deliveryFee == 0 ? c.success : c.accent,
                label:
                    store.deliveryFee == 0
                        ? l10n.freeDelivery
                        : l10n.deliveryFee(context.price(store.deliveryFee)),
              ),
              _InfoPill(
                icon: CupertinoIcons.bag_fill,
                iconColor: c.secondaryLabel,
                label: l10n.minimumOrder(context.price(store.minimumOrder)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: ShapeDecoration(
        color: c.card,
        shape: StadiumBorder(side: BorderSide(color: c.separator, width: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: iconColor),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: AppText.footnote.copyWith(
                color: c.label,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
