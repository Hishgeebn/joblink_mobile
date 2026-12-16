import '../../../../core/bloc/submit_cubit.dart';
import '../../data/notification_repository.dart';
import '../../domain/app_notification.dart';

class NotificationsCubit extends SubmitCubit<List<AppNotification>> {
  NotificationsCubit(this._repository);

  final NotificationRepository _repository;

  Future<void> load() => run(_repository.list);

  /// Marks it read here at once; the request runs in the background.
  void open(AppNotification n) {
    if (n.isRead) return;
    final items = state.data ?? const [];
    emit(
      SubmitState(
        status: SubmitStatus.success,
        data: [for (final i in items) i.id == n.id ? i.read() : i],
      ),
    );
    _repository.markRead(n.id).ignore();
  }
}
