import '../../data/models/notification_model.dart';
import '../../data/models/paginated_response.dart';

abstract class NotificationRepository {
  Future<PaginatedResponse<NotificationModel>> getNotifications(
      {int page = 1, int limit = 20});
  Future<void> markAsRead(String id);
  Future<void> markAllAsRead();
  Future<void> deleteNotification(String id);
}
