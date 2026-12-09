import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'notice.dart';

part 'notices_repository.g.dart';

/// Thrown when fetching notices fails.
class NoticesLoadException implements Exception {
  const NoticesLoadException([this.message = 'Failed to load notices']);
  final String message;

  @override
  String toString() => 'NoticesLoadException: $message';
}

/// Thrown when updating a notice read state fails.
class NoticeSaveException implements Exception {
  const NoticeSaveException([this.message = 'Failed to save notice state']);
  final String message;

  @override
  String toString() => 'NoticeSaveException: $message';
}

/// Contract for fetching and updating notices.
abstract interface class NoticesRepository {
  Future<List<Notice>> fetchNotices({bool unreadOnly = false});

  Future<void> markAsRead(String id);

  Future<void> markAsUnread(String id);

  Future<int> markAllAsRead();

  Future<void> resetReadState();
}

/// Domain-level repository provider overridden in `main.dart` with the data layer implementation.
@Riverpod(keepAlive: true)
NoticesRepository noticesRepository(Ref ref) {
  throw UnimplementedError('noticesRepositoryProvider must be overridden');
}
