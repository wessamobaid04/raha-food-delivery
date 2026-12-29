import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_photo.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/grouped_section.dart';
import '../../data/models/order.dart';
import '../../l10n/l10n.dart';
import '../../state/app_scope.dart';
import '../../state/shell_controller.dart';
import '../shared/large_title_bar.dart';
import 'order_details_screen.dart';

class OrdersTab extends StatefulWidget {
  const OrdersTab({super.key, required this.scrollController});

  final ScrollController scrollController;

  @override
  State<OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends State<OrdersTab> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    // Statuses are derived from elapsed time, so refresh them periodically.
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final l10n = context.l10n;

    return ListenableBuilder(
      listenable: scope.orders,
      builder: (context, _) {
        final now = DateTime.now().toUtc();
        final orders = scope.orders.orders;
        final active = [
          for (final o in orders)
            if (!o.cancelled && o.statusAt(now) != OrderStatus.delivered) o,
        ];
        final past = [
          for (final o in orders)
            if (o.cancelled || o.statusAt(now) == OrderStatus.delivered) o,
        ];

        return CustomScrollView(
          controller: widget.scrollController,
          slivers: [
            LargeTitleBar(title: l10n.ordersTitle, heroTag: AppTab.orders),
            if (orders.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.paddingOf(context).bottom,
                  ),
                  child: EmptyState(
                    icon: CupertinoIcons.cube_box,
                    title: l10n.ordersEmptyTitle,
                    message: l10n.ordersEmptyMessage,
                    action: AppButton.tinted(
                      label: l10n.ordersBrowseStores,
                      onPressed: () => scope.shell.select(AppTab.stores),
                    ),
                  ),
                ),
              )
            else ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                sliver: SliverList.list(
                  children: [
                    if (active.isNotEmpty) ...[
                      GroupedSection(
                        header: l10n.ordersActive,
                        dividerIndent: 86,
                        children: [
                          for (final order in active)
                            _OrderRow(order: order, now: now),
                        ],
                      ),
                      const SizedBox(height: 28),
                    ],
                    if (past.isNotEmpty)
                      GroupedSection(
                        header: l10n.ordersPast,
                        dividerIndent: 86,
                        children: [
                          for (final order in past)
                            _OrderRow(order: order, now: now),
                        ],
                      ),
                  ],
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

class _OrderRow extends StatelessWidget {
  const _OrderRow({required this.order, required this.now});

  final Order order;
  final DateTime now;

  String _dateLabel(BuildContext context) {
    final l10n = context.l10n;
    final locale = l10n.localeName;
    final placed = order.placedAt.toLocal();
    final today = DateUtils.dateOnly(now.toLocal());
    // Western digits, matching prices and the numbers people type.
    final time = (DateFormat.jm(locale)
      ..useNativeDigits = false).format(placed);
    final day = DateUtils.dateOnly(placed);
    if (day == today) return l10n.orderToday(time);
    if (day == today.subtract(const Duration(days: 1))) {
      return l10n.orderYesterday(time);
    }
    final date = (DateFormat.MMMd(locale)
      ..useNativeDigits = false).format(placed);
    return l10n.orderDate(date, time);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final summary = order.lines
        .map((line) => l10n.orderLineSummary(line.name, line.quantity))
        .join(l10n.listSeparator);

    return GroupedTile(
      onTap:
          () => Navigator.of(context).push(OrderDetailsScreen.route(order.id)),
      semanticLabel: order.storeName,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 14, 14, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRSuperellipse(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox.square(
                dimension: 58,
                child: AppPhoto(order.storePhotoId, width: 58),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          order.storeName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.headline.copyWith(color: c.label),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _StatusPill(status: order.statusAt(now)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _dateLabel(context),
                    style: AppText.footnote.copyWith(color: c.secondaryLabel),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.subheadline.copyWith(
                      color: c.secondaryLabel,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    context.price(order.total),
                    style: AppText.callout.copyWith(
                      color: c.label,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final (label, color) = switch (status) {
      OrderStatus.preparing => (l10n.orderStatusPreparing, c.accent),
      OrderStatus.onTheWay => (l10n.orderStatusOnTheWay, c.info),
      OrderStatus.delivered => (l10n.orderStatusDelivered, c.success),
      OrderStatus.cancelled => (l10n.orderStatusCancelled, c.destructive),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: ShapeDecoration(
        color: color.withValues(alpha: 0.14),
        shape: const StadiumBorder(),
      ),
      child: Text(
        label,
        style: AppText.caption1.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
