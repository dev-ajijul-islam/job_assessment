import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/notice.dart';
import '../../domain/notices_repository.dart';

part 'notices_controller.freezed.dart';
part 'notices_controller.g.dart';

/// Primary read/unread filter for the notice board.
enum NoticeFilter { all, unread }

/// One-shot UI feedback events emitted by [NoticesController].
sealed class NoticeUiEvent {
  const NoticeUiEvent();
}

class SaveNoticeFailedEvent extends NoticeUiEvent {
  const SaveNoticeFailedEvent({
    required this.noticeId,
    required this.attemptedMarkRead,
  });

  final String noticeId;
  final bool attemptedMarkRead;
}

class MarkAllReadFailedEvent extends NoticeUiEvent {
  const MarkAllReadFailedEvent();
}

class SwipeToggledEvent extends NoticeUiEvent {
  const SwipeToggledEvent({required this.noticeId, required this.markedRead});

  final String noticeId;
  final bool markedRead;
}

/// Immutable view state for [NoticesScreen].
@freezed
abstract class NoticesViewState with _$NoticesViewState {
  const NoticesViewState._();

  const factory NoticesViewState({
    required List<Notice> notices,
    @Default(NoticeFilter.all) NoticeFilter filter,
    NoticeCategory? selectedCategory,
    @Default(<String>{}) Set<String> expandedIds,
    @Default(<String>{}) Set<String> inFlightIds,
    @Default(false) bool isMarkingAll,
  }) = _NoticesViewState;

  int get unreadCount => notices.where((n) => !n.isRead).length;

  List<Notice> get filteredNotices {
    return notices.where((notice) {
      if (filter == NoticeFilter.unread && notice.isRead) {
        return false;
      }
      if (selectedCategory != null && notice.category != selectedCategory) {
        return false;
      }
      return true;
    }).toList();
  }
}

/// Holds the latest one-shot [NoticeUiEvent] for the screen to display a snackbar.
@Riverpod(keepAlive: true)
class NoticeUiEventNotifier extends _$NoticeUiEventNotifier {
  @override
  NoticeUiEvent? build() => null;

  void emit(NoticeUiEvent event) {
    state = event;
  }

  void clear() {
    state = null;
  }
}

/// Manages fetching, filtering, in-place expansion, and optimistic read updates.
@riverpod
class NoticesController extends _$NoticesController {
  @override
  Future<NoticesViewState> build() async {
    final repository = ref.watch(noticesRepositoryProvider);
    final notices = await repository.fetchNotices();
    return NoticesViewState(notices: notices);
  }

  Future<void> refresh() async {
    final previous = state.asData?.value;
    state = const AsyncLoading<NoticesViewState>();
    state = await AsyncValue.guard(() async {
      final notices = await ref.read(noticesRepositoryProvider).fetchNotices();
      return NoticesViewState(
        notices: notices,
        filter: previous?.filter ?? NoticeFilter.all,
        selectedCategory: previous?.selectedCategory,
        expandedIds: previous?.expandedIds ?? const <String>{},
      );
    });
  }

  void setFilter(NoticeFilter filter) {
    final current = state.asData?.value;
    if (current == null || current.filter == filter) return;
    state = AsyncData(current.copyWith(filter: filter));
  }

  void setCategory(NoticeCategory? category) {
    final current = state.asData?.value;
    if (current == null) return;
    final next = current.selectedCategory == category ? null : category;
    state = AsyncData(current.copyWith(selectedCategory: next));
  }

  /// Expands or collapses a notice in place. If unread, optimistically marks it read.
  Future<void> toggleExpand(String id) async {
    final current = state.asData?.value;
    if (current == null) return;

    final nextExpanded = Set<String>.from(current.expandedIds);
    final isExpanding = !nextExpanded.contains(id);
    if (isExpanding) {
      nextExpanded.add(id);
    } else {
      nextExpanded.remove(id);
    }

    state = AsyncData(current.copyWith(expandedIds: nextExpanded));

    if (isExpanding) {
      final notice = current.notices.where((n) => n.id == id).firstOrNull;
      if (notice != null && !notice.isRead) {
        await markAsRead(id);
      }
    }
  }

  /// Optimistically marks a notice as read with double-tap protection and rollback on error.
  Future<void> markAsRead(String id, {bool fromSwipe = false}) async {
    final current = state.asData?.value;
    if (current == null) return;
    if (current.inFlightIds.contains(id) || current.isMarkingAll) return;

    final target = current.notices.where((n) => n.id == id).firstOrNull;
    if (target == null || target.isRead) return;

    final nextInFlight = Set<String>.from(current.inFlightIds)..add(id);
    final optimisticNotices = current.notices
        .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
        .toList();

    state = AsyncData(
      current.copyWith(notices: optimisticNotices, inFlightIds: nextInFlight),
    );

    try {
      await ref.read(noticesRepositoryProvider).markAsRead(id);
      final latest = state.asData?.value;
      if (latest != null) {
        final cleared = Set<String>.from(latest.inFlightIds)..remove(id);
        state = AsyncData(latest.copyWith(inFlightIds: cleared));
      }
      if (fromSwipe) {
        ref
            .read(noticeUiEventProvider.notifier)
            .emit(SwipeToggledEvent(noticeId: id, markedRead: true));
      }
    } on NoticeSaveException {
      final latest = state.asData?.value;
      if (latest != null) {
        final rolledBack = latest.notices
            .map((n) => n.id == id ? n.copyWith(isRead: false) : n)
            .toList();
        final cleared = Set<String>.from(latest.inFlightIds)..remove(id);
        state = AsyncData(
          latest.copyWith(notices: rolledBack, inFlightIds: cleared),
        );
      }
      ref
          .read(noticeUiEventProvider.notifier)
          .emit(SaveNoticeFailedEvent(noticeId: id, attemptedMarkRead: true));
    }
  }

  /// Optimistically marks a notice as unread (for swipe-to-unread / undo) with rollback on error.
  Future<void> markAsUnread(String id, {bool fromSwipe = false}) async {
    final current = state.asData?.value;
    if (current == null) return;
    if (current.inFlightIds.contains(id) || current.isMarkingAll) return;

    final target = current.notices.where((n) => n.id == id).firstOrNull;
    if (target == null || !target.isRead) return;

    final nextInFlight = Set<String>.from(current.inFlightIds)..add(id);
    final optimisticNotices = current.notices
        .map((n) => n.id == id ? n.copyWith(isRead: false) : n)
        .toList();

    state = AsyncData(
      current.copyWith(notices: optimisticNotices, inFlightIds: nextInFlight),
    );

    try {
      await ref.read(noticesRepositoryProvider).markAsUnread(id);
      final latest = state.asData?.value;
      if (latest != null) {
        final cleared = Set<String>.from(latest.inFlightIds)..remove(id);
        state = AsyncData(latest.copyWith(inFlightIds: cleared));
      }
      if (fromSwipe) {
        ref
            .read(noticeUiEventProvider.notifier)
            .emit(SwipeToggledEvent(noticeId: id, markedRead: false));
      }
    } on NoticeSaveException {
      final latest = state.asData?.value;
      if (latest != null) {
        final rolledBack = latest.notices
            .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
            .toList();
        final cleared = Set<String>.from(latest.inFlightIds)..remove(id);
        state = AsyncData(
          latest.copyWith(notices: rolledBack, inFlightIds: cleared),
        );
      }
      ref
          .read(noticeUiEventProvider.notifier)
          .emit(SaveNoticeFailedEvent(noticeId: id, attemptedMarkRead: false));
    }
  }

  /// Optimistically marks all unread notices as read, rolling back on failure.
  Future<void> markAllAsRead() async {
    final current = state.asData?.value;
    if (current == null || current.isMarkingAll || current.unreadCount == 0) {
      return;
    }

    final previouslyUnreadIds = current.notices
        .where((n) => !n.isRead)
        .map((n) => n.id)
        .toSet();

    final optimisticNotices = current.notices
        .map((n) => n.copyWith(isRead: true))
        .toList();

    state = AsyncData(
      current.copyWith(notices: optimisticNotices, isMarkingAll: true),
    );

    try {
      await ref.read(noticesRepositoryProvider).markAllAsRead();
      final latest = state.asData?.value;
      if (latest != null) {
        state = AsyncData(latest.copyWith(isMarkingAll: false));
      }
    } on NoticeSaveException {
      final latest = state.asData?.value;
      if (latest != null) {
        final rolledBack = latest.notices
            .map(
              (n) => previouslyUnreadIds.contains(n.id)
                  ? n.copyWith(isRead: false)
                  : n,
            )
            .toList();
        state = AsyncData(
          latest.copyWith(notices: rolledBack, isMarkingAll: false),
        );
      }
      ref
          .read(noticeUiEventProvider.notifier)
          .emit(const MarkAllReadFailedEvent());
    }
  }

  /// Resets persisted read state and reloads notices.
  Future<void> resetAll() async {
    await ref.read(noticesRepositoryProvider).resetReadState();
    await refresh();
  }
}
