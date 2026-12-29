import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_photo.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/grouped_section.dart';
import '../../core/widgets/quantity_stepper.dart';
import '../../data/models/order.dart';
import '../../l10n/l10n.dart';
import '../../state/app_scope.dart';
import 'delivery_address_section.dart';

/// Presents the cart as an iOS sheet. Resolves to the placed [Order], or
/// null when the sheet is dismissed without ordering.
Future<Order?> showCartSheet(BuildContext context) async {
  final cart = AppScope.of(context).cart;
  final order = await showCupertinoSheet<Order>(
    context: context,
    showDragHandle: true,
    scrollableBuilder:
        (context, scrollController) =>
            CartSheet(scrollController: scrollController),
  );
  // Emptied only once the sheet has closed, so it doesn't flash an empty
  // cart while sliding away.
  if (order != null) cart.clear();
  return order;
}

class CartSheet extends StatelessWidget {
  const CartSheet({super.key, required this.scrollController});

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final scope = AppScope.of(context);
    final cart = scope.cart;

    return Material(
      color: c.groupedBackground,
      child: ListenableBuilder(
        listenable: Listenable.merge([cart, scope.settings]),
        builder: (context, _) {
          final store = cart.store;
          final header = Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 28, 12, 16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.cartTitle,
                        style: AppText.title1.copyWith(color: c.label),
                      ),
                      if (store != null)
                        Text(
                          store.name,
                          style: AppText.subheadline.copyWith(
                            color: c.secondaryLabel,
                          ),
                        ),
                    ],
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
          );

          if (store == null || cart.isEmpty) {
            return CustomScrollView(
              controller: scrollController,
              slivers: [
                SliverToBoxAdapter(child: header),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: CupertinoIcons.cart,
                    title: l10n.cartEmptyTitle,
                    message: l10n.cartEmptyMessage,
                  ),
                ),
              ],
            );
          }

          final shortBy = cart.shortOfMinimum;
          final address = scope.settings.address.trim();
          return Column(
            children: [
              Expanded(
                child: CustomScrollView(
                  controller: scrollController,
                  slivers: [
                    SliverToBoxAdapter(child: header),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverList.list(
                        children: [
                          GroupedSection(
                            dividerIndent: 84,
                            children: [
                              for (final line in cart.lines)
                                _CartLineRow(
                                  line: line,
                                  onIncrement: () {
                                    HapticFeedback.lightImpact();
                                    cart.add(store, line.item);
                                  },
                                  onDecrement: () {
                                    HapticFeedback.selectionClick();
                                    cart.remove(line.item);
                                  },
                                ),
                            ],
                          ),
                          const SizedBox(height: 28),
                          const DeliveryAddressSection(),
                          const SizedBox(height: 28),
                          GroupedSection(
                            header: l10n.cartPayment,
                            children: [
                              _PaymentRow(label: l10n.cartCashOnDelivery),
                            ],
                          ),
                          const SizedBox(height: 28),
                          GroupedSection(
                            dividerIndent: 16,
                            footer:
                                shortBy > 0
                                    ? Text(
                                      l10n.cartBelowMinimum(
                                        context.price(shortBy),
                                      ),
                                      style: TextStyle(color: c.destructive),
                                    )
                                    : null,
                            children: [
                              _SummaryRow(
                                label: l10n.cartSubtotal,
                                value: context.price(cart.subtotal),
                              ),
                              _SummaryRow(
                                label: l10n.cartDeliveryFee,
                                value:
                                    cart.deliveryFee == 0
                                        ? l10n.freeDelivery
                                        : context.price(cart.deliveryFee),
                                valueColor:
                                    cart.deliveryFee == 0 ? c.success : null,
                              ),
                              _SummaryRow(
                                label: l10n.cartTotal,
                                value: context.price(cart.total),
                                emphasized: true,
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: c.groupedBackground,
                  border: Border(
                    top: BorderSide(color: c.separator, width: 0.5),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  minimum: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: AppButton.filled(
                      label: l10n.cartPlaceOrder(context.price(cart.total)),
                      onPressed:
                          shortBy > 0 || address.isEmpty
                              ? null
                              : () {
                                HapticFeedback.mediumImpact();
                                final order = scope.orders.place(
                                  cart,
                                  address: address,
                                );
                                Navigator.of(context).pop(order);
                              },
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CartLineRow extends StatelessWidget {
  const _CartLineRow({
    required this.line,
    required this.onIncrement,
    required this.onDecrement,
  });

  final CartLine line;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 10, 12),
      child: Row(
        children: [
          ClipRSuperellipse(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox.square(
              dimension: 56,
              child: AppPhoto(line.item.photoId, width: 56),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.headline.copyWith(color: c.label),
                ),
                const SizedBox(height: 2),
                Text(
                  context.price(line.total),
                  style: AppText.subheadline.copyWith(color: c.secondaryLabel),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          QuantityStepper(
            quantity: line.quantity,
            onIncrement: onIncrement,
            onDecrement: onDecrement,
          ),
        ],
      ),
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 12),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: ShapeDecoration(
              color: c.success,
              shape: RoundedSuperellipseBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Icon(
              CupertinoIcons.money_dollar,
              size: 18,
              color: Color(0xFFFFFFFF),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: AppText.body.copyWith(color: c.label)),
          ),
          Icon(CupertinoIcons.checkmark_alt, size: 20, color: c.accent),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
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
          Text(value, style: style.copyWith(color: valueColor ?? c.label)),
        ],
      ),
    );
  }
}
