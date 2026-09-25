import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:vngrocery/core/bloc/close_safe_emit.dart';
import 'package:vngrocery/data/api/remote_data_source.dart';
import 'package:vngrocery/data/models.dart';
import 'package:vngrocery/data/repositories.dart';

class NotificationsState {
  final List<AppNotification> items;

  /// Counts every unread message the reader has, not only the ones on this
  /// page, because that is what the badge on the bell has to say.
  final int unread;

  final bool loading;
  final bool failed;

  const NotificationsState({
    this.items = const [],
    this.unread = 0,
    this.loading = false,
    this.failed = false,
  });

  NotificationsState copyWith({
    List<AppNotification>? items,
    int? unread,
    bool? loading,
    bool? failed,
  }) => NotificationsState(
    items: items ?? this.items,
    unread: unread ?? this.unread,
    loading: loading ?? this.loading,
    failed: failed ?? this.failed,
  );
}

/// The reader's inbox: what a moderator decided about their shop, product,
/// comment or freshness report.
///
/// Read state is changed on the server and then mirrored locally rather than
/// re-fetched: the list the reader is looking at should not reorder or lose
/// its scroll position because they tapped one row.
class NotificationsCubit extends Cubit<NotificationsState> with CloseSafeEmit {
  static const pageSize = 50;

  final AppRepositories _repositories;

  NotificationsCubit({AppRepositories? repositories})
    : _repositories = repositories ?? AppRepositories.instance,
      super(const NotificationsState());

  RemoteDataSource? get _remote => _repositories.products.remote;

  Future<void> load() async {
    final remote = _remote;
    if (remote == null) return;
    emit(state.copyWith(loading: true, failed: false));
    try {
      final (items, unread) = await remote.notifications(limit: pageSize);
      emit(state.copyWith(items: items, unread: unread, loading: false));
    } catch (_) {
      // Said out loud rather than shown as an empty inbox: "nothing here" and
      // "could not ask" are different answers, and only one of them means the
      // moderator never replied.
      emit(state.copyWith(loading: false, failed: true));
    }
  }

  Future<void> markRead(AppNotification notification) async {
    if (notification.read) return;
    final remote = _remote;
    if (remote == null) return;
    try {
      final unread = await remote.markNotificationRead(
        notification.notificationId,
      );
      emit(
        state.copyWith(
          items: [
            for (final item in state.items)
              item.notificationId == notification.notificationId
                  ? item.copyWith(read: true)
                  : item,
          ],
          unread: unread,
        ),
      );
    } catch (_) {
      // Left unread. The next load will show the truth either way, and a row
      // that greyed itself out on a failed write would hide a message.
    }
  }

  Future<void> markAllRead() async {
    final remote = _remote;
    if (remote == null) return;
    try {
      final unread = await remote.markAllNotificationsRead();
      emit(
        state.copyWith(
          items: [for (final item in state.items) item.copyWith(read: true)],
          unread: unread,
        ),
      );
    } catch (_) {
      emit(state.copyWith(failed: true));
    }
  }
}
