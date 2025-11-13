import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/auth_controller.dart';
import '../../../../main.dart' show kDemoMode;
import '../../domain/models/notification_model.dart';
import '../../data/repositories/notification_repository.dart';

/// Resolves the active customer UID for notification streams.
///
/// - Returns the authenticated Firebase UID when available.
/// - Falls back to a deterministic demo identifier if demo mode is enabled.
final notificationUserIdProvider = Provider<String?>((ref) {
  if (kDemoMode) {
    return 'demo-customer';
  }

  final authState = ref.watch(authControllerProvider);
  return authState.maybeWhen(
    authenticated: (user) => user.uid,
    orElse: () => null,
  );
});

/// Stream provider for unread notifications
final unreadNotificationsProvider = StreamProvider.autoDispose<List<HomigoNotification>>((ref) {
  final userId = ref.watch(notificationUserIdProvider);
  if (userId == null) {
    return Stream.value([]);
  }

  final repository = ref.watch(notificationRepositoryProvider);
  return repository.watchUnreadNotifications(userId);
});

/// Stream provider for all notifications
final allNotificationsProvider = StreamProvider.autoDispose<List<HomigoNotification>>((ref) {
  final userId = ref.watch(notificationUserIdProvider);
  if (userId == null) {
    return Stream.value([]);
  }

  final repository = ref.watch(notificationRepositoryProvider);
  return repository.watchNotifications(userId);
});

/// Computed provider: unread notification count
final unreadCountProvider = Provider.autoDispose<int>((ref) {
  final notifications = ref.watch(unreadNotificationsProvider);
  return notifications.when(
    data: (list) => list.length,
    loading: () => 0,
    error: (_, __) => 0,
  );
});

/// Computed provider: group notifications by type
final notificationsByTypeProvider = Provider.autoDispose<Map<NotificationType, List<HomigoNotification>>>((ref) {
  final notifications = ref.watch(allNotificationsProvider);
  return notifications.when(
    data: (list) {
      final grouped = <NotificationType, List<HomigoNotification>>{};
      for (final notification in list) {
        grouped.putIfAbsent(notification.type, () => []).add(notification);
      }
      return grouped;
    },
    loading: () => {},
    error: (_, __) => {},
  );
});

/// State notifier for notification actions
class NotificationStateNotifier extends AutoDisposeAsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> markAsRead(String notificationId) async {
    final userId = ref.read(notificationUserIdProvider);
    if (userId == null) return;

    final repository = ref.read(notificationRepositoryProvider);
    await repository.markAsRead(userId, notificationId);
  }

  Future<void> markAllAsRead() async {
    final userId = ref.read(notificationUserIdProvider);
    if (userId == null) return;

    final repository = ref.read(notificationRepositoryProvider);
    await repository.markAllAsRead(userId);
  }

  Future<void> deleteNotification(String notificationId) async {
    final userId = ref.read(notificationUserIdProvider);
    if (userId == null) return;

    final repository = ref.read(notificationRepositoryProvider);
    await repository.deleteNotification(userId, notificationId);
  }

  Future<void> clearAll() async {
    final userId = ref.read(notificationUserIdProvider);
    if (userId == null) return;

    final repository = ref.read(notificationRepositoryProvider);
    await repository.clearAllNotifications(userId);
  }

  Future<void> sendTestNotification({
    required String title,
    required String body,
    required NotificationType type,
  }) async {
    final userId = ref.read(notificationUserIdProvider);
    if (userId == null) return;

    final repository = ref.read(notificationRepositoryProvider);
    await repository.sendTestNotification(
      userId,
      title: title,
      body: body,
      type: type,
    );
  }
}

/// Riverpod provider for notification actions
final notificationStateProvider = AutoDisposeAsyncNotifierProvider<NotificationStateNotifier, void>(
  NotificationStateNotifier.new,
);
