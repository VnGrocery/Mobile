import 'package:flutter/material.dart';

import 'package:vngrocery/data/models.dart';
import 'package:vngrocery/l10n/app_localizations.dart';

/// Turns the log's action codes into Vietnamese.
///
/// The log speaks in `engagement.added` and `buyer_check.completed`, which is
/// server vocabulary. An unrecognised code falls back to the code itself
/// rather than to a blank row: a history that silently drops entries it does
/// not recognise is not a history.
class ActivityCopy {
  const ActivityCopy._();

  static String label(AppLocalizations l10n, ActivityEvent event) {
    final action = event.action.trim();
    // Only the status separates a like from a love; the action is the same.
    final added = action == 'engagement.added';
    return switch ((action, event.status.trim())) {
      ('engagement.added' || 'engagement.removed', 'follow') =>
        added ? l10n.activityFollowAdded : l10n.activityFollowRemoved,
      ('engagement.added' || 'engagement.removed', 'like') =>
        added ? l10n.activityLikeAdded : l10n.activityLikeRemoved,
      ('engagement.added' || 'engagement.removed', 'love') =>
        added ? l10n.activityLoveAdded : l10n.activityLoveRemoved,
      ('buyer_check.completed', _) => l10n.activityCheckCompleted,
      ('product_comment.created', _) => l10n.activityCommentCreated,
      ('product_comment.updated', _) => l10n.activityCommentUpdated,
      ('product_comment.deleted', _) => l10n.activityCommentDeleted,
      ('shop_review.created', _) => l10n.activityReviewCreated,
      ('shop_review.updated', _) => l10n.activityReviewUpdated,
      ('shop_review.deleted', _) => l10n.activityReviewDeleted,
      ('pledge.committed', _) => l10n.activityPledgeCommitted,
      ('pledge.revoked', _) => l10n.activityPledgeRevoked,
      ('pledge.reanchored', _) => l10n.activityPledgeReanchored,
      ('shop.created', _) => l10n.activityShopCreated,
      ('shop.updated', _) => l10n.activityShopUpdated,
      ('shop.deleted', _) => l10n.activityShopDeleted,
      ('shop.moderated', _) => l10n.activityShopModerated,
      ('product.created', _) => l10n.activityProductCreated,
      ('product.updated', _) => l10n.activityProductUpdated,
      ('product.deleted', _) => l10n.activityProductDeleted,
      ('product.moderated', _) => l10n.activityProductModerated,
      ('product.certification.reviewed', _) =>
        l10n.activityCertificationReviewed,
      ('product_comment.approved', _) => l10n.activityCommentApproved,
      ('product_comment.rejected', _) => l10n.activityCommentRejected,
      ('product_freshness_report.created', _) => l10n.activityFreshnessCreated,
      ('product_freshness_report.reviewed', _) =>
        l10n.activityFreshnessReviewed,
      ('product_freshness_report.moderated', _) =>
        l10n.activityFreshnessModerated,
      ('buyer_check.moderated', _) => l10n.activityCheckModerated,
      ('account.created', _) => l10n.activityAccountCreated,
      ('account.deleted', _) => l10n.activityAccountDeleted,
      _ => action,
    };
  }

  /// The icon for one entry.
  ///
  /// Read off the verb at the end of the action rather than off the whole
  /// code, so an action this build has never heard of still gets a sensible
  /// glyph instead of a blank space: `warehouse.archived` the server adds
  /// tomorrow lands on the archive icon without a change here.
  static IconData icon(ActivityEvent event) {
    final action = event.action.trim();
    // A like and a follow are the same action with a different status, so the
    // status decides before the verb does.
    if (action == 'engagement.added' || action == 'engagement.removed') {
      return switch (event.status.trim()) {
        'follow' => Icons.storefront_outlined,
        'love' => Icons.favorite_outline,
        _ => Icons.thumb_up_outlined,
      };
    }
    return iconForAction(action);
  }

  /// The glyph for an action code on its own, with no event around it.
  ///
  /// Split out so a notification about a moderation decision carries the same
  /// icon as the log entry behind it: the two are the same event described
  /// twice, and a reader should not have to work that out.
  static IconData iconForAction(String action) {
    final code = action.trim();
    final verb = code.contains('.')
        ? code.substring(code.lastIndexOf('.') + 1)
        : code;
    return switch (verb) {
      'created' => Icons.add_circle_outline,
      'updated' => Icons.edit_outlined,
      'deleted' => Icons.delete_outline,
      'moderated' => Icons.gavel_outlined,
      'reviewed' => Icons.fact_check_outlined,
      'approved' => Icons.check_circle_outline,
      'rejected' || 'revoked' => Icons.block_outlined,
      'committed' => Icons.link_outlined,
      'reanchored' => Icons.anchor_outlined,
      'replied' => Icons.reply_outlined,
      'added' => Icons.add_circle_outline,
      'removed' => Icons.remove_circle_outline,
      _ => Icons.circle_outlined,
    };
  }
}
