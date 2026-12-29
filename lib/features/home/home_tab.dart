import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Brightness, Icons, Theme;
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_mark.dart';
import '../../core/widgets/app_photo.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/reveal.dart';
import '../../core/widgets/theme_reveal.dart';
import '../../data/catalog.dart';
import '../../data/models/store.dart';
import '../../l10n/l10n.dart';
import '../../state/app_scope.dart';
import '../shared/large_title_bar.dart';
import '../stores/widgets/store_widgets.dart';
import 'offer_carousel.dart';
import 'order_tracking_card.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key, required this.scrollController});

  final ScrollController scrollController;

  /// The two-line headline changes with the time of day.
  (String, String) _headline(AppLocalizations l10n) {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 11) {
      return (l10n.homeMorningLine1, l10n.homeMorningLine2);
    }
    if (hour >= 11 && hour < 17) return (l10n.homeDayLine1, l10n.homeDayLine2);
    return (l10n.homeNightLine1, l10n.homeNightLine2);
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final c = context.colors;
    final l10n = context.l10n;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final (line1, line2) = _headline(l10n);

    return Stack(
      children: [
        const Positioned.fill(child: _Glow()),
        CustomScrollView(
          controller: scrollController,
          slivers: [
            SliverSafeArea(
              bottom: false,
              sliver: SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(20, 10, 10, 0),
                  child: Reveal(
                    child: _TopBar(
                      dark: dark,
                      onToggleTheme: (origin) {
                        HapticFeedback.mediumImpact();
                        // The new theme spreads out from the button.
                        ThemeReveal.of(context).run(
                          origin: origin,
                          change:
                              () => scope.settings.toggleTheme(
                                dark ? Brightness.dark : Brightness.light,
                              ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 20, 18),
                child: Reveal(
                  order: 1,
                  child: Semantics(
                    header: true,
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: '$line1\n'),
                          TextSpan(
                            text: line2,
                            // The second line turns blue on the dark
                            // background, where baby blue is readable.
                            style: dark ? TextStyle(color: c.highlight) : null,
                          ),
                        ],
                      ),
                      style: AppText.largeTitle.copyWith(
                        color: c.label,
                        fontSize: 38,
                        height: 1.3,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Reveal(
                  order: 2,
                  child: _SearchLauncher(
                    onPressed: () => scope.shell.openStores(focusSearch: true),
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: OrderTrackingCard()),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: Reveal(
                  order: 3,
                  child: _CategoryGrid(
                    onSelected:
                        (category) =>
                            scope.shell.openStores(category: category),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(child: SectionHeader(title: l10n.homeOffers)),
            const SliverToBoxAdapter(
              child: Reveal(
                order: 4,
                child: OfferCarousel(offers: Catalog.offers),
              ),
            ),
            SliverToBoxAdapter(
              child: SectionHeader(
                title: l10n.homeAllStores,
                actionLabel: l10n.commonSeeAll,
                onAction: () => scope.shell.openStores(),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList.separated(
                itemCount: Catalog.stores.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder:
                    (context, index) =>
                        _StoreCard(store: Catalog.stores[index]),
              ),
            ),
            const TabBarSpacer(),
          ],
        ),
      ],
    );
  }
}

/// Two soft circles behind the top of the screen: a warm one and a cool one.
class _Glow extends StatelessWidget {
  const _Glow();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget circle(double size, Color color) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
    return IgnorePointer(
      child: Stack(
        children: [
          PositionedDirectional(
            top: 60,
            end: -90,
            child: circle(260, c.glowWarm),
          ),
          PositionedDirectional(
            top: 380,
            start: -60,
            child: circle(150, c.glowCool),
          ),
        ],
      ),
    );
  }
}

/// Logo and wordmark, the delivery area, and the light/dark switch.
class _TopBar extends StatelessWidget {
  const _TopBar({required this.dark, required this.onToggleTheme});

  final bool dark;

  /// Called with the centre of the switch, in global coordinates.
  final ValueChanged<Offset> onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    return Row(
      children: [
        RockingAppMark(size: 48, semanticLabel: l10n.appName),
        const SizedBox(width: 12),
        Expanded(
          child: Semantics(
            label: '${l10n.deliverTo} ${l10n.defaultArea}',
            excludeSemantics: true,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(
                  CupertinoIcons.location,
                  size: 16,
                  color: dark ? c.highlight : c.secondaryLabel,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    l10n.defaultArea,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.subheadline.copyWith(
                      color: c.secondaryLabel,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 4),
        Builder(
          builder:
              (buttonContext) => AppIconButton(
                icon:
                    dark
                        ? CupertinoIcons.sun_max_fill
                        : CupertinoIcons.moon_fill,
                semanticLabel: dark ? l10n.switchToLight : l10n.switchToDark,
                background: c.card,
                foreground: dark ? c.highlight : c.label,
                onPressed: () {
                  final box = buttonContext.findRenderObject()! as RenderBox;
                  onToggleTheme(
                    box.localToGlobal(box.size.center(Offset.zero)),
                  );
                },
              ),
        ),
      ],
    );
  }
}

/// Looks like a search field; tapping it jumps to the Stores tab with the
/// real field focused.
class _SearchLauncher extends StatelessWidget {
  const _SearchLauncher({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final placeholder = context.l10n.searchPlaceholder;
    return Pressable(
      onPressed: onPressed,
      pressedScale: 0.98,
      semanticLabel: placeholder,
      child: Container(
        constraints: const BoxConstraints(minHeight: 50),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: ShapeDecoration(
          color: c.card,
          shape: StadiumBorder(side: BorderSide(color: c.separator)),
        ),
        child: ExcludeSemantics(
          child: Row(
            children: [
              Icon(CupertinoIcons.search, size: 20, color: c.secondaryLabel),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  placeholder,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.callout.copyWith(color: c.secondaryLabel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Four icon tiles, two per row. One is filled with the brand blue.
class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.onSelected});

  final ValueChanged<StoreCategory> onSelected;

  static const _icons = {
    StoreCategory.restaurants: Icons.local_fire_department_outlined,
    StoreCategory.cafes: Icons.local_cafe_outlined,
    StoreCategory.sweets: Icons.cake_outlined,
    StoreCategory.healthy: Icons.eco_outlined,
  };

  @override
  Widget build(BuildContext context) {
    Widget tile(StoreCategory category) => Expanded(
      child: _CategoryTile(
        icon: _icons[category]!,
        label: categoryLabel(context.l10n, category),
        highlighted: category == StoreCategory.cafes,
        onPressed: () => onSelected(category),
      ),
    );
    return Column(
      children: [
        Row(
          children: [
            tile(StoreCategory.restaurants),
            const SizedBox(width: 10),
            tile(StoreCategory.cafes),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            tile(StoreCategory.sweets),
            const SizedBox(width: 10),
            tile(StoreCategory.healthy),
          ],
        ),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.icon,
    required this.label,
    required this.highlighted,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final bool highlighted;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final foreground = highlighted ? c.onHighlight : c.label;
    return Pressable(
      onPressed: onPressed,
      semanticLabel: label,
      child: Container(
        constraints: const BoxConstraints(minHeight: 92),
        padding: const EdgeInsets.all(14),
        decoration: ShapeDecoration(
          color: highlighted ? c.highlight : c.card,
          shape: RoundedSuperellipseBorder(
            borderRadius: BorderRadius.circular(24),
            side:
                highlighted ? BorderSide.none : BorderSide(color: c.separator),
          ),
        ),
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, size: 28, color: foreground),
              const SizedBox(height: 10),
              Text(
                label,
                style: AppText.callout.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A store as its own rounded card with a blue "order" pill.
class _StoreCard extends StatelessWidget {
  const _StoreCard({required this.store});

  final Store store;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onPressed: () => openStore(context, store),
      pressedScale: 0.98,
      semanticLabel: store.name,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: ShapeDecoration(
          color: c.card,
          shape: RoundedSuperellipseBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: c.separator),
          ),
        ),
        child: Row(
          children: [
            ClipRSuperellipse(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox.square(
                dimension: 58,
                child: AppPhoto(store.coverPhotoId, width: 58),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    store.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.headline.copyWith(color: c.label),
                  ),
                  const SizedBox(height: 2),
                  StoreMeta(store: store),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ExcludeSemantics(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: ShapeDecoration(
                  color: c.highlight,
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  context.l10n.orderNow,
                  style: AppText.subheadline.copyWith(
                    color: c.onHighlight,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
