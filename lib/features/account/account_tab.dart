import 'package:flutter/cupertino.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/grouped_section.dart';
import '../../l10n/l10n.dart';
import '../../state/app_scope.dart';
import '../../state/shell_controller.dart';
import '../app_routes.dart';
import '../auth/login_screen.dart';
import '../shared/large_title_bar.dart';
import '../shared/user_avatar.dart';
import 'help_sheet.dart';
import 'language_sheet.dart';

const appVersion = '1.0.0';

class AccountTab extends StatelessWidget {
  const AccountTab({super.key, required this.scrollController});

  final ScrollController scrollController;

  Future<void> _signOut(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await showDestructiveActionSheet(
      context,
      message: l10n.accountSignOutConfirm,
      confirmLabel: l10n.accountSignOut,
    );
    if (!confirmed || !context.mounted) return;
    final scope = AppScope.of(context);
    scope.cart.clear();
    await scope.orders.clear();
    await scope.session.signOut();
    if (!context.mounted) return;
    AppRoutes.showLogin(context);
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final c = context.colors;
    final l10n = context.l10n;

    return ListenableBuilder(
      listenable: Listenable.merge([scope.session, scope.orders]),
      builder: (context, _) {
        final user = scope.session.user;
        return CustomScrollView(
          controller: scrollController,
          slivers: [
            LargeTitleBar(title: l10n.accountTitle, heroTag: AppTab.account),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              sliver: SliverList.list(
                children: [
                  _ProfileCard(
                    name: user?.name ?? l10n.accountGuestName,
                    detail: user == null ? null : (user.phone ?? user.email),
                    guestMessage:
                        user == null ? l10n.accountGuestMessage : null,
                    onSignIn:
                        user == null
                            ? () => Navigator.of(context).push(
                              CupertinoPageRoute<void>(
                                builder:
                                    (_) => const LoginScreen(
                                      presentedFromApp: true,
                                    ),
                              ),
                            )
                            : null,
                  ),
                  const SizedBox(height: 28),
                  GroupedSection(
                    children: [
                      GroupedRow(
                        icon: CupertinoIcons.gift_fill,
                        iconColor: const Color(0xFFFF9500),
                        title: l10n.accountRewards,
                        value: l10n.accountPoints(scope.orders.rewardPoints),
                      ),
                      GroupedRow(
                        icon: CupertinoIcons.creditcard_fill,
                        iconColor: const Color(0xFF007AFF),
                        title: l10n.accountWallet,
                        value: context.price(0),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  GroupedSection(
                    children: [
                      GroupedRow(
                        icon: CupertinoIcons.cube_box_fill,
                        iconColor: const Color(0xFF34C759),
                        title: l10n.accountYourOrders,
                        onTap: () => scope.shell.select(AppTab.orders),
                      ),
                      GroupedRow(
                        icon: CupertinoIcons.question_circle_fill,
                        iconColor: const Color(0xFF5856D6),
                        title: l10n.accountHelp,
                        onTap: () => showHelpSheet(context),
                      ),
                      GroupedRow(
                        icon: CupertinoIcons.globe,
                        iconColor: const Color(0xFF2F6FB5),
                        title: l10n.accountLanguage,
                        value:
                            l10n.localeName == 'ar'
                                ? l10n.languageArabic
                                : l10n.languageEnglish,
                        onTap: () => showLanguageSheet(context),
                      ),
                      GroupedRow(
                        icon: CupertinoIcons.info_circle_fill,
                        iconColor: const Color(0xFF8E8E93),
                        title: l10n.accountAbout,
                        onTap:
                            () => showAppAlert(
                              context,
                              title: l10n.appName,
                              message: l10n.aboutMessage(appVersion),
                            ),
                      ),
                    ],
                  ),
                  if (user != null) ...[
                    const SizedBox(height: 28),
                    GroupedSection(
                      children: [
                        GroupedRow(
                          title: l10n.accountSignOut,
                          destructive: true,
                          onTap: () => _signOut(context),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 20),
                  Center(
                    child: Text(
                      '${l10n.appName} · $appVersion',
                      style: AppText.footnote.copyWith(color: c.tertiaryLabel),
                    ),
                  ),
                ],
              ),
            ),
            const TabBarSpacer(),
          ],
        );
      },
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.name,
    this.detail,
    this.guestMessage,
    this.onSignIn,
  });

  final String name;
  final String? detail;
  final String? guestMessage;
  final VoidCallback? onSignIn;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ClipRSuperellipse(
      borderRadius: BorderRadius.circular(22),
      child: ColoredBox(
        color: c.card,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const UserAvatar(size: 64),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.title3.copyWith(color: c.label),
                        ),
                        if (detail != null)
                          Text(
                            detail!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textDirection: TextDirection.ltr,
                            style: AppText.subheadline.copyWith(
                              color: c.secondaryLabel,
                            ),
                          ),
                        if (guestMessage != null)
                          Text(
                            guestMessage!,
                            style: AppText.footnote.copyWith(
                              color: c.secondaryLabel,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              if (onSignIn != null) ...[
                const SizedBox(height: 16),
                AppButton.filled(
                  label: context.l10n.accountSignIn,
                  onPressed: onSignIn,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
