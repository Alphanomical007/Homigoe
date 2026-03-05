import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/design_tokens.dart';
import '../../../../shared/navigation/app_routes.dart';
import '../../../jobs/data/services/job_firestore_service.dart';
import '../../../jobs/presentation/pages/active_job_details_screen.dart';
import '../../../jobs/domain/models/provider_job.dart';
import '../../domain/models/provider_notification.dart';
import '../providers/notification_providers.dart';
import '../widgets/provider_notification_tile.dart';

class ProviderNotificationsPage extends ConsumerStatefulWidget {
  const ProviderNotificationsPage({super.key});

  static const String routeName = '/provider-notifications';

  @override
  ConsumerState<ProviderNotificationsPage> createState() =>
      _ProviderNotificationsPageState();
}

class _ProviderNotificationsPageState
    extends ConsumerState<ProviderNotificationsPage> {
  bool _isMarkingAllRead = false;
  bool _isOpeningTarget = false;
  bool _showUnreadOnly = false;

  double _bottomObstructionPadding(BuildContext context) {
    // Keep content clear of the global ProviderActivityPill + GlassBottomBar.
    final bottomSafe = MediaQuery.of(context).padding.bottom;
    return bottomSafe + 70 + 16 + DesignTokens.spacing12 + 200 + 24;
  }

  Future<void> _refresh() async {
    final String providerId = await ref.read(providerIdProvider.future);
    await ref
        .read(providerNotificationServiceProvider)
        .refreshLatest(providerId);
    ref.invalidate(providerNotificationsProvider);
    ref.invalidate(providerNotificationInboxProvider);
    await ref.read(providerNotificationsProvider.future);
    await ref.read(providerNotificationInboxProvider.future);
  }

  Future<void> _markAllAsRead(int unreadCount) async {
    if (unreadCount <= 0 || _isMarkingAllRead) {
      return;
    }
    setState(() => _isMarkingAllRead = true);
    try {
      final String providerId = await ref.read(providerIdProvider.future);
      await ref
          .read(providerNotificationServiceProvider)
          .markAllAsRead(providerId);
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to mark all notifications as read. Please try again.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isMarkingAllRead = false);
      }
    }
  }

  Future<void> _handleNotificationTap(ProviderNotification notification) async {
    if (!notification.isRead) {
      await ref
          .read(providerNotificationServiceProvider)
          .markAsRead(notification.id);
    }

    if (!mounted) {
      return;
    }

    final bool handled = await _openNotificationTarget(notification);
    if (!handled && mounted) {
      final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            notification.body.isNotEmpty
                ? notification.body
                : 'Notification opened',
          ),
        ),
      );
    }
  }

  Future<void> _markNotificationAsRead(
    ProviderNotification notification,
  ) async {
    if (!notification.isRead) {
      await ref
          .read(providerNotificationServiceProvider)
          .markAsRead(notification.id);
    }
  }

  Future<bool> _openNotificationTarget(
    ProviderNotification notification,
  ) async {
    if (_isOpeningTarget) {
      return true;
    }

    final String? deepLink = notification.deepLink;
    if (deepLink != null && deepLink.isNotEmpty) {
      try {
        Navigator.of(context).pushNamed(deepLink);
        return true;
      } catch (error, stackTrace) {
        debugPrint(
          'NotificationsPage: failed to navigate to $deepLink - $error',
        );
        debugPrintStack(stackTrace: stackTrace);
      }
    }

    final String? orderId = notification.orderId;
    if (orderId != null && orderId.isNotEmpty) {
      final JobFirestoreService jobService = ref.read(
        jobFirestoreServiceProvider,
      );
      setState(() => _isOpeningTarget = true);
      try {
        final ProviderJob? job = await jobService.getJobById(orderId);
        if (!mounted) {
          return true;
        }
        if (job == null) {
          _showErrorBanner(
            'Job details unavailable. It may have been removed.',
          );
          return false;
        }

        await Navigator.of(context).push(
          AppRoutes.slide<void>(ActiveJobDetailsScreen(job: job),
            settings: RouteSettings(name: 'job-details/$orderId'),
          ),
        );
        return true;
      } catch (error, stackTrace) {
        debugPrint('NotificationsPage: error opening job $orderId - $error');
        debugPrintStack(stackTrace: stackTrace);
        _showErrorBanner('Could not open the job details. Please try again.');
        return false;
      } finally {
        if (mounted) {
          setState(() => _isOpeningTarget = false);
        }
      }
    }

    return false;
  }

  void _showErrorBanner(String message) {
    if (!mounted) {
      return;
    }
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final notificationsAsync = ref.watch(providerNotificationsProvider);
    final inboxAsync = ref.watch(providerNotificationInboxProvider);
    final width = MediaQuery.sizeOf(context).width;
    final horizontalInset = width >= 1200
      ? 40.0
      : width >= 900
        ? 24.0
        : 20.0;

    final int unreadCount = inboxAsync.when<int>(
      data: (summary) => summary?.unreadCount ?? 0,
      loading: () => 0,
      error: (error, stackTrace) {
        debugPrint('NotificationsPage: inbox summary error - $error');
        debugPrintStack(stackTrace: stackTrace);
        return 0;
      },
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (_isMarkingAllRead)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else if (unreadCount > 0)
            TextButton.icon(
              onPressed: () => _markAllAsRead(unreadCount),
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
                textStyle: const TextStyle(fontWeight: FontWeight.w600),
              ),
              icon: const Icon(Icons.done_all),
              label: const Text('Mark all'),
            ),
        ],
      ),
      body: notificationsAsync.when(
        data: (notifications) {
          final visibleNotifications = _showUnreadOnly
              ? notifications.where((n) => !n.isRead).toList(growable: false)
              : notifications;

          return RefreshIndicator(
            color: DesignTokens.primary,
            onRefresh: _refresh,
            child: visibleNotifications.isEmpty
                ? ListView(
                  padding: EdgeInsets.fromLTRB(
                    horizontalInset,
                    64,
                    horizontalInset,
                    64 + _bottomObstructionPadding(context),
                  ),
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 980),
                        child: _showUnreadOnly
                            ? const _ErrorStateLikeEmpty(
                                icon: Icons.mark_email_read_outlined,
                                title: 'All caught up',
                                message: 'No unread notifications right now.',
                              )
                            : const _EmptyState(),
                      ),
                    ),
                  ],
                )
              : ListView.separated(
                  padding: EdgeInsets.fromLTRB(
                    horizontalInset,
                    14,
                    horizontalInset,
                    _bottomObstructionPadding(context),
                  ),
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: visibleNotifications.length + 1,
                  itemBuilder: (BuildContext context, int index) {
                    if (index == 0) {
                      return Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 980),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              FilterChip(
                                label: Text('Total ${notifications.length}'),
                                selected: !_showUnreadOnly,
                                onSelected: (_) => setState(() => _showUnreadOnly = false),
                              ),
                              FilterChip(
                                label: Text('Unread $unreadCount'),
                                selected: _showUnreadOnly,
                                onSelected: (value) => setState(() => _showUnreadOnly = value),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    final ProviderNotification notification =
                        visibleNotifications[index - 1];
                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 980),
                        child: ProviderNotificationTile(
                          notification: notification,
                          onTap: () => _handleNotificationTap(notification),
                          onMarkAsRead: notification.isRead
                              ? null
                              : () => _markNotificationAsRead(notification),
                        ),
                      ),
                    );
                  },
                  separatorBuilder: (BuildContext context, int index) =>
                      SizedBox(height: index == 0 ? 10 : 12),
                ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object error, StackTrace stackTrace) {
          debugPrint('NotificationsPage: $error');
          return RefreshIndicator(
            color: DesignTokens.primary,
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                horizontalInset,
                64,
                horizontalInset,
                64 + _bottomObstructionPadding(context),
              ),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 980),
                    child: const _ErrorState(),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: DesignTokens.surfaceMuted,
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Icon(
            Icons.notifications_outlined,
            color: DesignTokens.textMuted,
            size: 36,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'No notifications yet',
          style: DesignTokens.titleMedium.copyWith(
            color: DesignTokens.textHigh,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Updates about bookings, payouts, and system alerts will show up here.',
          style: DesignTokens.bodyMedium.copyWith(
            color: DesignTokens.textMuted,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: DesignTokens.error.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Icon(
            Icons.wifi_off,
            color: DesignTokens.error,
            size: 36,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Notifications offline',
          style: DesignTokens.titleMedium.copyWith(
            color: DesignTokens.textHigh,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'We could not reach the server. Pull down to try again.',
          style: DesignTokens.bodyMedium.copyWith(
            color: DesignTokens.textMuted,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _ErrorStateLikeEmpty extends StatelessWidget {
  const _ErrorStateLikeEmpty({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: DesignTokens.surfaceMuted,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Icon(
            icon,
            color: DesignTokens.textMuted,
            size: 36,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          title,
          style: DesignTokens.titleMedium.copyWith(
            color: DesignTokens.textHigh,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          message,
          style: DesignTokens.bodyMedium.copyWith(
            color: DesignTokens.textMuted,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
