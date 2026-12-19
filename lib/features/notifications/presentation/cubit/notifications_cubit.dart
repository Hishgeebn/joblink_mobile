import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/network/api_exception.dart';
import '../../data/notification_repository.dart';
import '../../domain/app_notification.dart';

/// The user's notifications, a page at a time.
class NotificationsCubit extends Cubit<SubmitState<List<AppNotification>>> {
  NotificationsCubit(this._repository) : super(const SubmitState());

  final NotificationRepository _repository;

  int _page = 0;
  bool _hasMore = false;
  bool _loadingMore = false;

  /// Whether older notifications are still on the server.
  bool get hasMore => _hasMore;

  /// The first page again. What is shown stays until it arrives, so a pull to
  /// refresh doesn't blank the list.
  Future<void> load() async {
    if (state.isLoading) return;
    emit(SubmitState(status: SubmitStatus.loading, data: state.data));
    try {
      final p = await _repository.list();
      if (isClosed) return;
      _page = 1;
      _hasMore = p.hasMore;
      emit(SubmitState(status: SubmitStatus.success, data: p.items));
    } catch (e) {
      if (isClosed) return;
      emit(
        SubmitState(
          status: SubmitStatus.failure,
          data: state.data,
          error: ApiException.from(e).message,
        ),
      );
    }
  }

  /// The next page, appended. Quietly does nothing if one is on its way.
  Future<void> loadMore() async {
    if (!_hasMore || _loadingMore || state.isLoading) return;
    _loadingMore = true;
    try {
      final p = await _repository.list(page: _page + 1);
      if (isClosed) return;
      _page++;
      _hasMore = p.hasMore;
      final have = {for (final n in state.data ?? const []) n.id};
      emit(
        SubmitState(
          status: SubmitStatus.success,
          data: [
            ...?state.data,
            // New ones arriving shift the pages; skip what is already here.
            for (final n in p.items)
              if (!have.contains(n.id)) n,
          ],
        ),
      );
    } catch (_) {
      // Tried again on the next scroll.
    } finally {
      _loadingMore = false;
    }
  }

  /// Marks it read here at once; turns it back to unread if the request
  /// fails.
  Future<void> open(AppNotification n) async {
    if (n.isRead) return;
    _replace(n.id, n.read());
    try {
      await _repository.markRead(n.id);
    } catch (_) {
      if (!isClosed) _replace(n.id, n);
    }
  }

  void _replace(int id, AppNotification replacement) {
    final items = state.data;
    if (items == null) return;
    emit(
      SubmitState(
        status: state.status,
        data: [for (final i in items) i.id == id ? replacement : i],
        error: state.error,
      ),
    );
  }
}
