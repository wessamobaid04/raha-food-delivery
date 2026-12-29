import 'package:flutter/cupertino.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_photo.dart';
import '../../../core/widgets/glass.dart';
import '../../../core/widgets/grouped_section.dart';
import '../../../core/widgets/pressable.dart';
import '../../../data/models/store.dart';
import '../../../l10n/l10n.dart';
import '../store_details_screen.dart';

String categoryLabel(AppLocalizations l10n, StoreCategory? category) =>
    switch (category) {
      null => l10n.categoryAll,
      StoreCategory.restaurants => l10n.categoryRestaurants,
      StoreCategory.cafes => l10n.categoryCafes,
      StoreCategory.sweets => l10n.categorySweets,
      StoreCategory.healthy => l10n.categoryHealthy,
    };

void openStore(BuildContext context, Store store) =>
    Navigator.of(context).push(StoreDetailsScreen.route(store));

/// "★ 4.8 · 30–45 دقيقة · توصيل 50 ل.س" on one line.
class StoreMeta extends StatelessWidget {
  const StoreMeta({super.key, required this.store, this.style});

  final Store store;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final base = style ?? AppText.footnote.copyWith(color: c.secondaryLabel);
    final fee =
        store.deliveryFee == 0
            ? l10n.freeDelivery
            : l10n.deliveryFee(context.price(store.deliveryFee));

    return Text.rich(
      TextSpan(
        style: base,
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Icon(
              CupertinoIcons.star_fill,
              size: (base.fontSize ?? 13) * 0.95,
              color: const Color(0xFFFFB400),
            ),
          ),
          TextSpan(
            text: ' ${context.rating(store.rating)}',
            style: TextStyle(color: c.label, fontWeight: FontWeight.w600),
          ),
          TextSpan(
            text:
                '  ·  ${l10n.deliveryTime(store.deliveryMinutesMin, store.deliveryMinutesMax)}',
          ),
          TextSpan(
            text: '  ·  $fee',
            style:
                store.deliveryFee == 0
                    ? TextStyle(color: c.success, fontWeight: FontWeight.w600)
                    : null,
          ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// A list row with a thumbnail, used inside a [GroupedSection].
class StoreRow extends StatelessWidget {
  const StoreRow({super.key, required this.store, this.matchedDish});

  final Store store;
  final String? matchedDish;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return GroupedTile(
      onTap: () => openStore(context, store),
      semanticLabel: store.name,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 10, 12),
        child: Row(
          children: [
            ClipRSuperellipse(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox.square(
                dimension: 72,
                child: AppPhoto(store.coverPhotoId, width: 72),
              ),
            ),
            const SizedBox(width: 14),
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
                  Text(
                    store.cuisine,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.subheadline.copyWith(
                      color: c.secondaryLabel,
                    ),
                  ),
                  const SizedBox(height: 4),
                  StoreMeta(store: store),
                  if (matchedDish != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      context.l10n.storesMatchedDish(matchedDish!),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.footnote.copyWith(
                        color: c.accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(CupertinoIcons.forward, size: 18, color: c.tertiaryLabel),
          ],
        ),
      ),
    );
  }
}

/// A large photo card for horizontal carousels.
class StoreCard extends StatelessWidget {
  const StoreCard({super.key, required this.store, this.width = 260});

  final Store store;
  final double width;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onPressed: () => openStore(context, store),
      semanticLabel: store.name,
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRSuperellipse(
              borderRadius: BorderRadius.circular(20),
              child: AspectRatio(
                aspectRatio: 16 / 10,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppPhoto(store.coverPhotoId, width: width),
                    if (store.deliveryFee == 0)
                      PositionedDirectional(
                        top: 10,
                        start: 10,
                        child: Glass(
                          borderRadius: BorderRadius.circular(20),
                          shadow: false,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            child: Text(
                              context.l10n.freeDelivery,
                              style: AppText.caption1.copyWith(
                                color: c.label,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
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
          ],
        ),
      ),
    );
  }
}

/// Horizontally scrolling filter capsules.
class CategoryChips extends StatelessWidget {
  const CategoryChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final StoreCategory? selected;
  final ValueChanged<StoreCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final options = <StoreCategory?>[null, ...StoreCategory.values];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (final option in options)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: Pressable(
                onPressed: () => onSelected(option),
                selected: option == selected,
                semanticLabel: categoryLabel(l10n, option),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  constraints: const BoxConstraints(minHeight: 38),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 8,
                  ),
                  decoration: ShapeDecoration(
                    color: option == selected ? c.accent : c.card,
                    shape: StadiumBorder(
                      side:
                          option == selected
                              ? BorderSide.none
                              : BorderSide(color: c.separator, width: 0.5),
                    ),
                  ),
                  child: ExcludeSemantics(
                    child: Text(
                      categoryLabel(l10n, option),
                      style: AppText.subheadline.copyWith(
                        color: option == selected ? c.onAccent : c.label,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A section title with an optional trailing action, used on Home.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 28, 12, 10),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: AppText.title2.copyWith(color: c.label),
              ),
            ),
          ),
          if (actionLabel != null)
            Pressable(
              onPressed: onAction,
              semanticLabel: actionLabel,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Center(
                    child: Text(
                      actionLabel!,
                      style: AppText.body.copyWith(color: c.accent),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
