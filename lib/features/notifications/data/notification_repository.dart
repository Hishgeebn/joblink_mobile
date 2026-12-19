import '../../../core/network/api_client.dart';
import '../domain/app_notification.dart';

/// A page of notifications, newest first.
typedef NotificationPage = ({List<AppNotification> items, bool hasMore});

class NotificationRepository {
  NotificationRepository(this._api);

  final ApiClient _api;

  static const pageSize = 30;

  Future<NotificationPage> list({int page = 1}) async {
    final res = await _api.dio.get<dynamic>(
      'notifications/',
      queryParameters: {'page': page, 'page_size': pageSize},
    );
    final data = res.data;
    final rows = data is Map ? data['results'] as List : data as List;
    return (
      items: rows
          .cast<Map<String, dynamic>>()
          .map(AppNotification.fromJson)
          .toList(),
      hasMore: data is Map && data['next'] != null,
    );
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
