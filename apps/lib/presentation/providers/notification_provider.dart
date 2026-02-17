import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/notification_model.dart';
import '../../data/providers/repository_providers.dart';

class NotificationState {
  final List<NotificationModel> notifications;
  final bool isLoading;
  final String? error;
  final int totalCount;
  final int currentPage;
  final bool hasReachedMax;

  NotificationState({
    this.notifications = const [],
    this.isLoading = false,
    this.error,
    this.totalCount = 0,
    this.currentPage = 1,
    this.hasReachedMax = false,
  });

  NotificationState copyWith({
    List<NotificationModel>? notifications,
    bool? isLoading,
    String? error,
    int? totalCount,
    int? currentPage,
    bool? hasReachedMax,
  }) {
    return NotificationState(
      notifications: notifications ?? this.notifications,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      totalCount: totalCount ?? this.totalCount,
      currentPage: currentPage ?? this.currentPage,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }
}

class NotificationNotifier extends StateNotifier<NotificationState> {
  final Ref ref;

  NotificationNotifier(this.ref) : super(NotificationState());

  Future<void> fetchNotifications({bool refresh = false}) async {
    if (state.isLoading || (state.hasReachedMax && !refresh)) return;

    if (refresh) {
      state =
          state.copyWith(isLoading: true, currentPage: 1, notifications: []);
    } else {
      state = state.copyWith(isLoading: true);
    }

    try {
      final repo = ref.read(notificationRepositoryProvider);
      final response = await repo.getNotifications(
        page: state.currentPage,
      );

      state = state.copyWith(
        notifications: [...state.notifications, ...response.data],
        isLoading: false,
        totalCount: response.pagination.totalCount,
        currentPage: state.currentPage + 1,
        hasReachedMax:
            response.pagination.currentPage >= response.pagination.totalPages,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      await ref.read(notificationRepositoryProvider).markAsRead(id);
      state = state.copyWith(
        notifications: state.notifications.map((n) {
          if (n.id == id) {
            return NotificationModel(
              id: n.id,
              userId: n.userId,
              title: n.title,
              message: n.message,
              type: n.type,
              isRead: true,
              createdAt: n.createdAt,
              metadata: n.metadata,
            );
          }
          return n;
        }).toList(),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await ref.read(notificationRepositoryProvider).markAllAsRead();
      state = state.copyWith(
        notifications: state.notifications.map((n) {
          return NotificationModel(
            id: n.id,
            userId: n.userId,
            title: n.title,
            message: n.message,
            type: n.type,
            isRead: true,
            createdAt: n.createdAt,
            metadata: n.metadata,
          );
        }).toList(),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> deleteNotification(String id) async {
    try {
      await ref.read(notificationRepositoryProvider).deleteNotification(id);
      state = state.copyWith(
        notifications: state.notifications.where((n) => n.id != id).toList(),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

final notificationProvider =
    StateNotifierProvider<NotificationNotifier, NotificationState>((ref) {
  return NotificationNotifier(ref);
});

final unreadNotificationCountProvider = Provider<int>((ref) {
  final state = ref.watch(notificationProvider);
  return state.notifications.where((n) => !n.isRead).length;
});
