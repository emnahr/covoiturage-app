import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_state.dart';
import '../../../core/widgets/app_loading_state.dart';
import '../../../core/widgets/app_responsive_layout.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../bookings/presentation/booking_providers.dart';
import '../../bookings/presentation/driver_request_sheet.dart';
import '../../dashboard/presentation/dashboard_navigation.dart';
import '../domain/app_notification.dart';
import 'notification_providers.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);
    final userId = ref.watch(authSessionProvider).asData?.value?.user.id;
    return AppResponsiveContent(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Notifications',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                IconButton(
                  tooltip: 'Actualiser',
                  onPressed: () => ref.invalidate(notificationsProvider),
                  icon: const Icon(Icons.refresh_rounded),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: notifications.when(
                loading: () => const AppLoadingState(
                  message: 'Chargement des notifications…',
                ),
                error: (error, _) => AppErrorState(
                  title: 'Notifications indisponibles',
                  message: error is AppException
                      ? error.message
                      : 'Impossible de charger les notifications.',
                  onRetry: () => ref.invalidate(notificationsProvider),
                ),
                data: (items) => items.isEmpty
                    ? const AppEmptyState(
                        title: 'Aucune notification',
                        message:
                            'Les mises à jour de réservation apparaîtront ici.',
                        icon: Icons.notifications_none_rounded,
                      )
                    : ListView.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return AppCard(
                            onTap: () => _onTap(context, ref, item, userId),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  item.isRead
                                      ? Icons.notifications_none_rounded
                                      : Icons.notifications_active_outlined,
                                  color: item.isRead
                                      ? AppColors.mutedForeground
                                      : AppColors.primary,
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(item.message),
                                      if (item.type == 'reservation_request')
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: AppSpacing.xs,
                                          ),
                                          child: Text(
                                            'Appuyez pour accepter ou refuser',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  color: AppColors.primary,
                                                ),
                                          ),
                                        ),
                                      if (item.boardingSecret
                                          case final secret?)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: AppSpacing.sm,
                                          ),
                                          child: SelectableText(
                                            'Code d’embarquement : $secret',
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleSmall
                                                ?.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                          ),
                                        ),
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(
                                        _formatDate(item.createdAt),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: AppColors.mutedForeground,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (!item.isRead && userId != null)
                                  IconButton(
                                    tooltip: 'Marquer comme lue',
                                    onPressed: () async {
                                      try {
                                        await ref
                                            .read(
                                              notificationRepositoryProvider,
                                            )
                                            .markRead(
                                              notificationId: item.id,
                                              userId: userId,
                                            );
                                        ref.invalidate(notificationsProvider);
                                      } catch (error) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    error is AppException
                                                        ? error.message
                                                        : 'La mise à jour a échoué.',
                                                  ),
                                                ),
                                              );
                                        }
                                      }
                                    },
                                    icon: const Icon(
                                      Icons.mark_email_read_outlined,
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onTap(
    BuildContext context,
    WidgetRef ref,
    AppNotification item,
    String? userId,
  ) async {
    if (!item.isRead && userId != null) {
      try {
        await ref
            .read(notificationRepositoryProvider)
            .markRead(notificationId: item.id, userId: userId);
        ref.invalidate(notificationsProvider);
      } catch (_) {}
    }
    if (!context.mounted) return;
    final reservationId = item.payload['reservation_id'];
    if (item.type == 'reservation_request' && reservationId is String) {
      await openDriverRequestSheet(context, ref, reservationId);
      return;
    }
    const passengerTypes = {
      'reservation_accepted',
      'reservation_cancelled',
      'boarding_verified',
    };
    if (passengerTypes.contains(item.type)) {
      ref.invalidate(myReservationsProvider);
      ref
          .read(dashboardNavigatorProvider.notifier)
          .go(
            'reservations',
            reservationsTab: 0,
            reservationId: reservationId is String ? reservationId : null,
          );
    }
  }

  static String _formatDate(DateTime value) =>
      '${value.day.toString().padLeft(2, '0')}/'
      '${value.month.toString().padLeft(2, '0')}/${value.year} '
      '${value.hour.toString().padLeft(2, '0')}:'
      '${value.minute.toString().padLeft(2, '0')}';
}
