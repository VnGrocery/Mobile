import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:vngrocery/core/ui/app_feedback.dart';
import 'package:vngrocery/data/session.dart';
import 'package:vngrocery/features/account/controllers/session_cubit.dart';
import 'package:vngrocery/features/account/widgets/account_components.dart';
import 'package:vngrocery/features/cart/controllers/cart_bloc.dart';
import 'package:vngrocery/features/cart/controllers/cart_event.dart';
import 'package:vngrocery/features/notifications/controllers/notifications_cubit.dart';
import 'package:vngrocery/l10n/app_localizations.dart';
import 'package:vngrocery/routes/app_routes.dart';
import 'package:vngrocery/theme/app_colors.dart';
import 'package:vngrocery/theme/app_palette.dart';
import 'package:vngrocery/theme/theme_controller.dart';

class AccountTab extends StatefulWidget {
  final double bottomContentInset;
  final ValueChanged<int>? onSelectTab;

  const AccountTab({super.key, this.bottomContentInset = 0, this.onSelectTab});

  @override
  State<AccountTab> createState() => _AccountTabState();
}

class _AccountTabState extends State<AccountTab> {
  /// Loaded only when signed in: a guest has no inbox and should not trigger
  /// unauthenticated 401s on cold start.
  late final NotificationsCubit _notifications = NotificationsCubit();
  bool _loadedNotifications = false;

  @override
  void initState() {
    super.initState();
    if (SessionManager.instance.isLoggedIn) {
      _loadedNotifications = true;
      _notifications.load();
    }
  }

  @override
  void dispose() {
    _notifications.close();
    super.dispose();
  }

  bool _upgradingToSeller = false;

  void _selectTab(int index) => widget.onSelectTab?.call(index);

  Future<void> _becomeSeller(BuildContext context) async {
    if (_upgradingToSeller) return;
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    setState(() => _upgradingToSeller = true);
    try {
      await context.read<SessionCubit>().becomeSeller();
      if (!context.mounted) return;
      AppFeedback.showSnackBar(
        context,
        isEn
            ? 'Seller mode unlocked! Set up your stall now.'
            : 'Đã mở quyền bán hàng! Hãy thiết lập thông tin sạp của bạn.',
      );
      await Navigator.pushNamed(context, Routes.sellerShop);
    } catch (_) {
      if (!context.mounted) return;
      AppFeedback.showSnackBar(
        context,
        isEn
            ? 'Could not activate seller mode. Please try again.'
            : 'Chưa thể mở sạp lúc này. Vui lòng thử lại.',
        icon: Icons.error_outline,
      );
    } finally {
      if (mounted) setState(() => _upgradingToSeller = false);
    }
  }

  Future<void> _editProfile(BuildContext context) async {
    final session = context.read<SessionCubit>().state;
    if (!session.isLoggedIn) {
      Navigator.pushNamed(context, Routes.auth);
      return;
    }
    final saved = await showAccountEditProfileSheet(
      context,
      initialName: session.displayName,
      initialEmail: session.email,
      onSave: (name, email) async {
        await context.read<SessionCubit>().updateProfileRemote(
          displayName: name,
        );
      },
    );

    if (saved == true && context.mounted) {
      AppFeedback.showSnackBar(
        context,
        AppLocalizations.of(context).accountProfileUpdated,
      );
    }
  }

  void _showHelp(BuildContext context) {
    showAccountHelpSheet(context);
  }

  Future<void> _logout(BuildContext context) async {
    final session = context.read<SessionCubit>().state;
    if (!session.isLoggedIn) {
      Navigator.pushNamed(context, Routes.auth);
      return;
    }
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.accountLogoutTitle),
        content: Text(l10n.accountLogoutPrompt),
        actions: [
          TextButton(
            key: const ValueKey('account.logout_dialog.cancel_button'),
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            key: const ValueKey('account.logout_dialog.confirm_button'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              l10n.accountLogoutTitle,
              style: const TextStyle(color: AppColors.primaryGreen),
            ),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      try {
        context.read<CartBloc>().add(const CartCleared());
      } catch (_) {
        // Widget tests may mount AccountTab without a CartBloc ancestor.
      }
      await context.read<SessionCubit>().logoutRemote();
      if (!context.mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, Routes.auth, (r) => false);
    }
  }

  void _switchSellerMode(bool sellerMode) {
    final l10n = AppLocalizations.of(context);
    context.read<SessionCubit>().setSellerMode(sellerMode);
    AppFeedback.showSnackBar(
      context,
      sellerMode
          ? l10n.accountModeSwitchedSeller
          : l10n.accountModeSwitchedBuyer,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = context.watch<SessionCubit>().state;
    final isSeller = session.isSeller;
    if (session.isLoggedIn && !_loadedNotifications) {
      _loadedNotifications = true;
      _notifications.load();
    } else if (!session.isLoggedIn && _loadedNotifications) {
      _loadedNotifications = false;
    }

    return Scaffold(
      backgroundColor: context.palette.appBackground,
      appBar: AppBar(
        title: Text(
          l10n.accountProfileTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.only(bottom: widget.bottomContentInset),
        children: [
          if (!session.isLoggedIn)
            _GuestSignInCard(
              onSignIn: () => Navigator.pushNamed(context, Routes.auth),
            )
          else
            AccountProfileSummary(
              displayName: session.displayName,
              email: session.email,
              isSeller: isSeller,
              canSell: session.canSell,
              onSellerModeChanged: _switchSellerMode,
              upgradingToSeller: _upgradingToSeller,
              onBecomeSeller: () => _becomeSeller(context),
            ),
          AccountSectionLabel(l10n.accountCurrentMode),
          AccountModeCard(isSeller: isSeller),
          if (isSeller) ...[
            AccountSectionLabel(l10n.accountSellerManagement),
            AccountMenuItem(
              icon: Icons.inventory_2,
              label: l10n.accountMyProducts,
              onTap: () => _selectTab(1),
            ),
            AccountMenuItem(
              icon: Icons.store,
              label: l10n.accountStoreInfo,
              onTap: () => _selectTab(2),
            ),
          ],
          // A buyer section used to repeat "Explore stores" and "Scan products"
          // here, which are already the bottom nav destinations. It also broke
          // when the map tab was merged away: the hardcoded tab indexes then
          // pointed at the wrong screens.
          // The reader's own record of what they checked. Nothing but scanning
          // a product at a stall puts anything in it, so it sits with their
          // account rather than on a discovery screen.
          AccountSectionLabel(l10n.accountMyActivity),
          AccountMenuItem(
            icon: Icons.fact_check_outlined,
            label: l10n.accountMyChecks,
            onTap: () => Navigator.pushNamed(context, Routes.myChecks),
          ),
          // The signed trail behind everything else in this section: what was
          // followed, liked, commented and checked, and whether each entry
          // still matches the hash it was written with.
          AccountMenuItem(
            key: const ValueKey('account.activity_history_button'),
            icon: Icons.history,
            label: l10n.accountActivityHistory,
            onTap: () => Navigator.pushNamed(context, Routes.activityHistory),
          ),
          // What a moderator decided, rather than what the reader did. The
          // count is fetched with the tab so a seller learns a listing was
          // reviewed without opening the screen to check.
          BlocProvider.value(
            value: _notifications,
            child: BlocBuilder<NotificationsCubit, NotificationsState>(
              builder: (context, state) => AccountMenuItem(
                key: const ValueKey('account.notifications_button'),
                icon: Icons.notifications_none,
                label: l10n.accountNotifications,
                badge: state.unread > 0 ? '${state.unread}' : '',
                onTap: () async {
                  await Navigator.pushNamed(context, Routes.notifications);
                  // Reading them there changes the count here.
                  await _notifications.load();
                },
              ),
            ),
          ),
          AccountSectionLabel(l10n.accountSettings),
          ValueListenableBuilder<ThemeMode>(
            valueListenable: ThemeController.instance.mode,
            builder: (context, mode, _) => AccountSwitchItem(
              icon: Icons.dark_mode,
              label: l10n.accountDarkMode,
              value: mode == ThemeMode.dark,
              onChanged: ThemeController.instance.setDark,
            ),
          ),
          const AccountLanguageItem(),
          AccountMenuItem(
            icon: Icons.edit,
            label: l10n.accountEditProfile,
            onTap: () => _editProfile(context),
          ),
          AccountMenuItem(
            icon: Icons.lock_reset,
            label: l10n.authChangePassword,
            onTap: () => Navigator.pushNamed(context, Routes.changePassword),
          ),
          AccountMenuItem(
            icon: Icons.help,
            label: l10n.accountHelpAndSupport,
            onTap: () => _showHelp(context),
          ),
          AccountLogoutButton(
            selectorKey: 'account.logout_button',
            onTap: () => _logout(context),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

class _GuestSignInCard extends StatelessWidget {
  final VoidCallback onSignIn;

  const _GuestSignInCard({required this.onSignIn});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: palette.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: palette.positiveBg,
                  child: Icon(
                    Icons.person_outline,
                    color: palette.greenInk,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEn ? 'Browsing as guest' : 'Đang xem ở chế độ khách',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isEn
                            ? 'Sign in to save checks, leave reviews, or open your own market stall.'
                            : 'Đăng nhập để lưu lượt kiểm tra, đánh giá sạp hoặc đăng ký mở sạp bán hàng.',
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.35,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onSignIn,
                icon: const Icon(Icons.login, size: 18),
                label: Text(
                  isEn ? 'Sign in / Create account' : 'Đăng nhập / Tạo tài khoản',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
