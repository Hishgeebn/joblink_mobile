import '../../../core/network/api_client.dart';
import '../domain/app_notification.dart';

class NotificationRepository {
  NotificationRepository(this._api);

  final ApiClient _api;

  Future<List<AppNotification>> list() async {
    final res = await _api.dio.get<dynamic>(
      'notifications/',
      queryParameters: {'page_size': 100},
    );
    final data = res.data;
    final rows = data is Map ? data['results'] as List : data as List;
    return rows
        .cast<Map<String, dynamic>>()
        .map(AppNotification.fromJson)
        .toList();
  }

  Future<int> unreadCount() async {
    final res = await _api.dio.get<Map<String, dynamic>>(
      'notifications/unread-count/',
    );
    return res.data!['count'] as int;
  }

  Future<void> markRead(int id) =>
      _api.dio.post<void>('notifications/$id/read/');

  Future<void> markAllRead() => _api.dio.post<void>('notifications/read-all/');
}
