import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_empty_state.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/sk_sidebar_drawer.dart';
import '../bloc/notifications_bloc.dart';
import '../bloc/notifications_event.dart';
import '../bloc/notifications_state.dart';
import '../widgets/notification_card.dart';
import '../widgets/notifications_filter_chips.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      drawer: const SkSidebarDrawer(),
      body: SafeArea(
        child: Column(
          children: [
            // 1. Header
            _buildHeader(context, l10n),
            const SizedBox(height: SkSpacing.sm),

            // 2. Filter Chips
            BlocBuilder<NotificationsBloc, NotificationsState>(
              builder: (context, state) {
                final currentFilter = (state is NotificationsLoadedState)
                    ? state.currentFilter
                    : (state is NotificationsEmptyState)
                        ? state.currentFilter
                        : NotificationFilter.all;

                return NotificationsFilterChips(
                  currentFilter: currentFilter,
                  onFilterSelected: (filter) {
                    context.read<NotificationsBloc>().add(
                          FilterNotificationsEvent(filter),
                        );
                  },
                );
              },
            ),
            const SizedBox(height: SkSpacing.sm),

            // 3. Notifications List / Empty / Loading / Error
            Expanded(
              child: BlocBuilder<NotificationsBloc, NotificationsState>(
                builder: (context, state) {
                  if (state is NotificationsLoadingState || state is NotificationsInitialState) {
                    return const Center(
                      child: CircularProgressIndicator(color: SkColors.primary),
                    );
                  }

                  if (state is NotificationsErrorState) {
                    return Center(
                      child: Padding(
                        padding: SkSpacing.paddingMd,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error_outline_rounded, size: 48, color: SkColors.error),
                            const SizedBox(height: SkSpacing.sm),
                            Text(
                              state.message,
                              style: const TextStyle(color: SkColors.error),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: SkSpacing.md),
                            ElevatedButton(
                              onPressed: () => context.read<NotificationsBloc>().add(
                                    const FetchNotificationsEvent(),
                                  ),
                              child: Text(l10n.retry),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (state is NotificationsEmptyState) {
                    return SkEmptyState(
                      title: l10n.noNotificationsTitle,
                      message: l10n.noNotificationsMessage,
                      icon: Icons.notifications_off_outlined,
                    );
                  }

                  if (state is NotificationsLoadedState) {
                    final items = state.filteredNotifications;

                    if (items.isEmpty) {
                      return SkEmptyState(
                        title: l10n.noNotificationsTitle,
                        message: l10n.noNotificationsMessage,
                        icon: Icons.notifications_paused_outlined,
                      );
                    }

                    return RefreshIndicator(
                      color: SkColors.primary,
                      onRefresh: () async {
                        context.read<NotificationsBloc>().add(
                              const FetchNotificationsEvent(),
                            );
                      },
                      child: ListView.separated(
                        padding: const EdgeInsets.only(
                          left: SkSpacing.md,
                          right: SkSpacing.md,
                          top: SkSpacing.xs,
                          bottom: SkSpacing.xl,
                        ),
                        itemCount: items.length,
                        separatorBuilder: (context, index) => const SizedBox(height: SkSpacing.sm),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return NotificationCard(
                            item: item,
                            onTap: () {
                              if (!item.isRead) {
                                context.read<NotificationsBloc>().add(
                                      MarkNotificationAsReadEvent(item.id),
                                    );
                              }
                              if (item.targetRoute != null && item.targetRoute!.isNotEmpty) {
                                context.push(
                                  item.targetRoute!,
                                  extra: item.relatedOrderId,
                                );
                              }
                            },
                            onMarkAsRead: () {
                              context.read<NotificationsBloc>().add(
                                    MarkNotificationAsReadEvent(item.id),
                                  );
                            },
                            onDelete: () {
                              context.read<NotificationsBloc>().add(
                                    DeleteNotificationEvent(item.id),
                                  );
                            },
                          );
                        },
                      ),
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations l10n) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headerTextColor = isDark ? Colors.white : const Color(0xFF0F172A);

    return BlocBuilder<NotificationsBloc, NotificationsState>(
      builder: (context, state) {
        final unreadCount = (state is NotificationsLoadedState) ? state.unreadCount : 0;

        return SkGlassCard(
          padding: const EdgeInsets.symmetric(
            horizontal: SkSpacing.md,
            vertical: SkSpacing.xs,
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/home');
                  }
                },
                icon: const Icon(Icons.arrow_back_rounded, color: SkColors.primary),
                tooltip: 'Back',
              ),
              const SizedBox(width: SkSpacing.xs),
              Expanded(
                child: Row(
                  children: [
                    Text(
                      l10n.notificationsTitle,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: headerTextColor,
                          ),
                    ),
                    if (unreadCount > 0) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: SkColors.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$unreadCount',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: SkColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (unreadCount > 0)
                TextButton.icon(
                  onPressed: () {
                    context.read<NotificationsBloc>().add(
                          const MarkAllNotificationsAsReadEvent(),
                        );
                  },
                  icon: const Icon(Icons.done_all_rounded, size: 16, color: SkColors.primary),
                  label: Text(
                    l10n.markAllAsRead,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: SkColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
