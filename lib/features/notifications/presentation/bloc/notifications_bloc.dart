import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/notification_item.dart';
import '../../domain/entities/notification_type.dart';
import '../../domain/usecases/notifications_usecases.dart';
import 'notifications_event.dart';
import 'notifications_state.dart';

class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  final GetNotificationsUseCase getNotificationsUseCase;
  final MarkNotificationAsReadUseCase markNotificationAsReadUseCase;
  final MarkAllNotificationsAsReadUseCase markAllNotificationsAsReadUseCase;
  final DeleteNotificationUseCase deleteNotificationUseCase;
  final AddNotificationUseCase addNotificationUseCase;

  List<NotificationItem> _allNotifications = [];
  NotificationFilter _currentFilter = NotificationFilter.all;

  NotificationsBloc({
    required this.getNotificationsUseCase,
    required this.markNotificationAsReadUseCase,
    required this.markAllNotificationsAsReadUseCase,
    required this.deleteNotificationUseCase,
    required this.addNotificationUseCase,
  }) : super(const NotificationsInitialState()) {
    on<FetchNotificationsEvent>(_onFetchNotifications);
    on<MarkNotificationAsReadEvent>(_onMarkAsRead);
    on<MarkAllNotificationsAsReadEvent>(_onMarkAllAsRead);
    on<DeleteNotificationEvent>(_onDeleteNotification);
    on<CreateNotificationEvent>(_onCreateNotification);
    on<FilterNotificationsEvent>(_onFilterNotifications);
  }

  Future<void> _onFetchNotifications(
    FetchNotificationsEvent event,
    Emitter<NotificationsState> emit,
  ) async {
    emit(const NotificationsLoadingState());
    try {
      _allNotifications = List.from(await getNotificationsUseCase.execute());
      _emitFilteredState(emit);
    } catch (e) {
      emit(NotificationsErrorState('Failed to load notifications: ${e.toString()}'));
    }
  }

  Future<void> _onMarkAsRead(
    MarkNotificationAsReadEvent event,
    Emitter<NotificationsState> emit,
  ) async {
    try {
      await markNotificationAsReadUseCase.execute(event.notificationId);
      final index = _allNotifications.indexWhere((n) => n.id == event.notificationId);
      if (index != -1) {
        _allNotifications[index] = _allNotifications[index].copyWith(isRead: true);
      }
      _emitFilteredState(emit);
    } catch (e) {
      emit(NotificationsErrorState('Failed to mark notification as read: ${e.toString()}'));
    }
  }

  Future<void> _onMarkAllAsRead(
    MarkAllNotificationsAsReadEvent event,
    Emitter<NotificationsState> emit,
  ) async {
    try {
      await markAllNotificationsAsReadUseCase.execute();
      _allNotifications = _allNotifications.map((n) => n.copyWith(isRead: true)).toList();
      _emitFilteredState(emit);
    } catch (e) {
      emit(NotificationsErrorState('Failed to mark all as read: ${e.toString()}'));
    }
  }

  Future<void> _onDeleteNotification(
    DeleteNotificationEvent event,
    Emitter<NotificationsState> emit,
  ) async {
    try {
      await deleteNotificationUseCase.execute(event.notificationId);
      _allNotifications.removeWhere((n) => n.id == event.notificationId);
      _emitFilteredState(emit);
    } catch (e) {
      emit(NotificationsErrorState('Failed to delete notification: ${e.toString()}'));
    }
  }

  Future<void> _onCreateNotification(
    CreateNotificationEvent event,
    Emitter<NotificationsState> emit,
  ) async {
    try {
      final newItem = await addNotificationUseCase.execute(event.item);
      _allNotifications.insert(0, newItem);
      _emitFilteredState(emit);
    } catch (e) {
      emit(NotificationsErrorState('Failed to create notification: ${e.toString()}'));
    }
  }

  void _onFilterNotifications(
    FilterNotificationsEvent event,
    Emitter<NotificationsState> emit,
  ) {
    _currentFilter = event.filter;
    _emitFilteredState(emit);
  }

  void _emitFilteredState(Emitter<NotificationsState> emit) {
    final filtered = _applyFilter(_allNotifications, _currentFilter);
    final unreadCount = _allNotifications.where((n) => !n.isRead).length;

    if (filtered.isEmpty) {
      emit(NotificationsEmptyState(currentFilter: _currentFilter));
    } else {
      emit(NotificationsLoadedState(
        notifications: List.unmodifiable(_allNotifications),
        filteredNotifications: List.unmodifiable(filtered),
        unreadCount: unreadCount,
        currentFilter: _currentFilter,
      ));
    }
  }

  List<NotificationItem> _applyFilter(
    List<NotificationItem> items,
    NotificationFilter filter,
  ) {
    switch (filter) {
      case NotificationFilter.all:
        return items;
      case NotificationFilter.unread:
        return items.where((n) => !n.isRead).toList();
      case NotificationFilter.jobs:
        return items.where((n) => _isJobNotification(n.type)).toList();
      case NotificationFilter.system:
        return items.where((n) => !_isJobNotification(n.type)).toList();
    }
  }

  bool _isJobNotification(NotificationType type) {
    return type == NotificationType.newJob ||
        type == NotificationType.jobAssignment ||
        type == NotificationType.jobUpdate ||
        type == NotificationType.scheduleUpdate ||
        type == NotificationType.verificationUpdate;
  }
}
