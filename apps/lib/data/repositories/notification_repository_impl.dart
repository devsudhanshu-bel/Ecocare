import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../domain/repositories/notification_repository.dart';
import '../models/notification_model.dart';
import '../models/paginated_response.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final ApiClient _apiClient;

  NotificationRepositoryImpl(this._apiClient);

  @override
  Future<PaginatedResponse<NotificationModel>> getNotifications({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await _apiClient.client.get(
        ApiConstants.notificationsEndpoint,
        queryParameters: {
          'page': page,
          'limit': limit,
        },
      );

      return PaginatedResponse<NotificationModel>.fromJson(
        response.data,
        NotificationModel.fromJson,
      );
    } catch (e) {
      if (e is DioException) {
        throw Exception(e.response?.data['message'] ??
            'Failed to fetch notifications: ${e.message}');
      }
      throw Exception('Failed to fetch notifications: $e');
    }
  }

  @override
  Future<void> markAsRead(String id) async {
    try {
      await _apiClient.client.put(ApiConstants.notificationReadEndpoint(id));
    } catch (e) {
      if (e is DioException) {
        throw Exception(e.response?.data['message'] ??
            'Failed to mark notification as read: ${e.message}');
      }
      throw Exception('Failed to mark notification as read: $e');
    }
  }

  @override
  Future<void> markAllAsRead() async {
    try {
      await _apiClient.client.put(ApiConstants.notificationReadAllEndpoint);
    } catch (e) {
      if (e is DioException) {
        throw Exception(e.response?.data['message'] ??
            'Failed to mark all notifications as read: ${e.message}');
      }
      throw Exception('Failed to mark all notifications as read: $e');
    }
  }

  @override
  Future<void> deleteNotification(String id) async {
    try {
      await _apiClient.client
          .delete('${ApiConstants.notificationsEndpoint}/$id');
    } catch (e) {
      if (e is DioException) {
        throw Exception(e.response?.data['message'] ??
            'Failed to delete notification: ${e.message}');
      }
      throw Exception('Failed to delete notification: $e');
    }
  }
}
