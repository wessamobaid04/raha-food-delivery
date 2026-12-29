import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/grouped_section.dart';
import '../../data/models/order.dart';
import '../../l10n/l10n.dart';
import '../../state/app_scope.dart';

/// One order's full detail. While the order is still [OrderStatus.preparing]
/// — the same window real delivery apps use, before the store has started
/// cooking — the person can cancel it or change the delivery address.
/// Afterwards the screen is read-only, with a short note explaining why.
class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({super.key, required this.orderId});

  final String orderId;

  static Route<void> route(String orderId) => CupertinoPageRoute<void>(
    builder: (_) => OrderDetailsScreen(orderId: orderId),
  );

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  late final TextEditingController _address;
  bool _addressDirty = false;
  bool _cancelling = false;

  @override
  void initState() {
    super.initState();
    _address = TextEditingController();
  }

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final c = context.colors;
    final l10n = context.l10n;

    return ListenableBuilder(
      listenable: scope.orders,
      builder: (context, _) {
        Order? order;
        for (final o in scope.orders.orders) {
          if (o.id == widget.orderId) {
            order = o;
            break;
          }
        }
        if (order == null) {
          // The order was cleared (e.g. sign-out) while this screen was open.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) Navigator.of(context).maybePop();
          });
          return const SizedBox.shrink();
        }
        // Keep the field in sync with the stored address until the person
        // starts editing it; once dirty, their typing takes over.
        if (!_addressDirty) _address.text = order.address ?? '';

        final now = DateTime.now().toUtc();
        final canModify = order.canModifyAt(now);

        return Scaffold(
          backgroundColor: c.groupedBackground,
          appBar: AppBar(
            backgroundColor: c.groupedBackground,
            leading: CupertinoNavigationBarBackButton(color: c.accent),
            title: Text(order.storeName),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _dateLabel(context, order, now),
                        style: AppText.subheadline.copyWith(
                          color: c.secondaryLabel,
                        ),
                      ),
                    ),
                    _StatusPill(status: order.statusAt(now)),
                  ],
                ),
                const SizedBox(height: 16),
                GroupedSection(
                  header: l10n.orderItemsLabel,
                  children: [
                    for (final line in order.lines)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.orderLineSummary(line.name, line.quantity),
                                style: AppText.body.copyWith(color: c.label),
                              ),
                            ),
                            Text(
                              context.price(line.unitPrice * line.quantity),
                              style: AppText.body.copyWith(
                                color: c.secondaryLabel,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                GroupedSection(
                  dividerIndent: 16,
                  children: [
                    _SummaryRow(
                      label: l10n.cartSubtotal,
                      value: context.price(order.subtotal),
                    ),
                    _SummaryRow(
                      label: l10n.cartDeliveryFee,
                      value:
                          order.deliveryFee == 0
                              ? l10n.freeDelivery
                              : context.price(order.deliveryFee),
                    ),
                    _SummaryRow(
                      label: l10n.cartTotal,
                      value: context.price(order.total),
                      emphasized: true,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _AddressSection(
                  order: order,
                  controller: _address,
                  editable: canModify,
                  dirty: _addressDirty,
                  onChanged: () => setState(() => _addressDirty = true),
                  onSave: () async {
                    scope.orders.updateOrderAddress(
                      order!.id,
                      _address.text.trim(),
                    );
                    setState(() => _addressDirty = false);
                    FocusScope.of(context).unfocus();
                  },
                ),
                if (!canModify) ...[
                  const SizedBox(height: 16),
                  Text(
                    switch (order.statusAt(now)) {
                      OrderStatus.onTheWay => l10n.orderCannotModifyOnTheWay,
                      OrderStatus.delivered => l10n.orderCannotModifyDelivered,
                      OrderStatus.cancelled => l10n.orderCannotModifyCancelled,
                      OrderStatus.preparing => '',
                    },
                    textAlign: TextAlign.center,
                    style: AppText.footnote.copyWith(color: c.secondaryLabel),
                  ),
                ],
                if (canModify) ...[
                  const SizedBox(height: 28),
                  AppButton.plain(
                    label: l10n.orderCancelButton,
                    color: c.destructive,
                    onPressed:
                        _cancelling ? null : () => _cancel(context, order!.id),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _cancel(BuildContext context, String orderId) async {
    final l10n = context.l10n;
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.orderCancelConfirmTitle,
      message: l10n.orderCancelConfirmMessage,
      confirmLabel: l10n.orderCancelButton,
      cancelLabel: l10n.orderCancelKeep,
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    setState(() => _cancelling = true);
    HapticFeedback.mediumImpact();
    AppScope.of(context).orders.cancelOrder(orderId);
  }

  String _dateLabel(BuildContext context, Order order, DateTime now) {
    final l10n = context.l10n;
    final locale = l10n.localeName;
    final placed = order.placedAt.toLocal();
    final today = DateUtils.dateOnly(now.toLocal());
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
}

class _AddressSection extends StatelessWidget {
  const _AddressSection({
    required this.order,
    required this.controller,
    required this.editable,
    required this.dirty,
    required this.onChanged,
    required this.onSave,
  });

  final Order order;
  final TextEditingController controller;
  final bool editable;
  final bool dirty;
  final VoidCallback onChanged;
  final Future<void> Function() onSave;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;

    if (!editable) {
      return GroupedSection(
        header: l10n.cartAddress,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  CupertinoIcons.location,
                  size: 20,
                  color: c.secondaryLabel,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    order.address?.trim().isNotEmpty == true
                        ? order.address!
                        : l10n.orderNoAddress,
                    style: AppText.body.copyWith(color: c.label),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return GroupedSection(
      header: l10n.cartAddress,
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
                  controller: controller,
                  onChanged: (_) => onChanged(),
                  minLines: 1,
                  maxLines: 3,
                  maxLength: 200,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => onSave(),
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
        if (dirty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: AppButton.tinted(
                label: l10n.orderSaveAddressButton,
                onPressed: onSave,
              ),
            ),
          ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final style = emphasized ? AppText.headline : AppText.body;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: style.copyWith(
                color: emphasized ? c.label : c.secondaryLabel,
              ),
            ),
          ),
          Text(value, style: style.copyWith(color: c.label)),
        ],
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
