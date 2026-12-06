import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:vngrocery/data/models.dart';
import 'package:vngrocery/data/repositories.dart';
import 'package:vngrocery/features/activity/activity_copy.dart';
import 'package:vngrocery/features/notifications/controllers/notifications_cubit.dart';
import 'package:vngrocery/features/seller_shop/widgets/seller_empty_state.dart';
import 'package:vngrocery/l10n/app_localizations.dart';
import 'package:vngrocery/routes/app_routes.dart';
import 'package:vngrocery/theme/app_colors.dart';
import 'package:vngrocery/theme/app_palette.dart';
import 'package:vngrocery/utils/format.dart';

/// What a moderator decided, addressed to the person it happened to.
///
/// The server raises these when it approves a shop, rules on a certification
/// or publishes a comment, so this is the only screen in the app that tells a
/// seller their listing was reviewed without them going looking for it.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late final NotificationsCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = NotificationsCubit()..load();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocProvider.value(
      value: _cubit,
      child: BlocBuilder<NotificationsCubit, NotificationsState>(
        builder: (context, state) => Scaffold(
          appBar: AppBar(
            title: Text(l10n.notificationsTitle),
            actions: [
              if (state.unread > 0)
                TextButton(
                  key: const ValueKey('notifications.mark_all'),
                  onPressed: _cubit.markAllRead,
                  child: Text(l10n.notificationsMarkAllRead),
                ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: _cubit.load,
            child: _body(context, state, l10n),
          ),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    NotificationsState state,
    AppLocalizations l10n,
  ) {
    if (state.loading && state.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.items.isEmpty) {
      // A failed request and an empty inbox look the same until one of them
      // says so.
      return ListView(
        children: [
          const SizedBox(height: 48),
          state.failed
              ? SellerEmptyState(
                  icon: Icons.cloud_off,
                  title: l10n.notificationsFailed,
                  body: l10n.commentsFailedBody,
                  actionLabel: l10n.activityRetry,
                  onAction: _cubit.load,
                )
              : SellerEmptyState(
                  icon: Icons.notifications_none,
                  title: l10n.notificationsEmptyTitle,
                  body: l10n.notificationsEmptyBody,
                  actionLabel: l10n.activityRetry,
                  onAction: _cubit.load,
                ),
        ],
      );
    }
    return ListView.separated(
      key: const ValueKey('notifications.list'),
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: state.items.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) => _NotificationRow(
        notification: state.items[index],
        onTap: () => _openNotification(state.items[index]),
      ),
    );
  }

  Future<void> _openNotification(AppNotification item) async {
    await _cubit.markRead(item);
    if (!mounted) return;
    final type = item.resourceType.trim().toLowerCase();
    final id = item.resourceId.trim();
    if (id.isEmpty) return;

    if (type == 'shop') {
      await Navigator.pushNamed(
        context,
        Routes.storeDetail,
        arguments: StoreDetailArgs(id),
      );
      return;
    }
    if (type == 'product' || type == 'certification') {
      final product = AppRepositories.instance.products.byIdOrNull(id);
      if (product != null) {
        await Navigator.pushNamed(
          context,
          Routes.productDetail,
          arguments: ProductDetailArgs(
            shopId: product.shopId,
            productId: product.id,
          ),
        );
        return;
      }
      await Navigator.pushNamed(context, Routes.activityHistory);
      return;
    }
    if (type == 'product_freshness_report' || type == 'buyer_check') {
      await Navigator.pushNamed(context, Routes.myChecks);
      return;
    }
    if (type == 'product_comment' || type == 'comment') {
      final product = AppRepositories.instance.products.byIdOrNull(id);
      if (product != null) {
        await Navigator.pushNamed(
          context,
          Routes.productDetail,
          arguments: ProductDetailArgs(
            shopId: product.shopId,
            productId: product.id,
          ),
        );
        return;
      }
      await Navigator.pushNamed(context, Routes.activityHistory);
    }
  }
}

class _NotificationRow extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onTap;

  const _NotificationRow({required this.notification, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final unread = !notification.read;
    return ListTile(
      // Unread rows carry a tint as well as the dot: colour alone is not a
      // signal somebody with low vision can use.
      tileColor: unread ? AppColors.trustGreenBg : null,
      leading: Icon(
        // The same glyph mapping the change history uses, so a moderation
        // message and the log entry behind it look like the same event.
        ActivityCopy.iconForAction(notification.kind),
        color: unread ? AppColors.trustGreen : palette.iconMuted,
      ),
      title: Text(
        notification.title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: unread ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (notification.body.isNotEmpty)
            Text(
              notification.body,
              style: TextStyle(fontSize: 13, color: palette.textSecondary),
            ),
          if (notification.createdAt != null)
            Text(
              formatDateTime(notification.createdAt!),
              style: TextStyle(fontSize: 11, color: palette.textTertiary),
            ),
        ],
      ),
      trailing: unread
          ? const Icon(Icons.circle, size: 10, color: AppColors.trustGreen)
          : null,
      onTap: onTap,
    );
  }
}
